"""Comprobaciones estáticas de alcance y datos de My Walking House."""
import csv
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "games" / "my-walking-house"

class MyWalkingHouseStaticTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.config = (GAME / "src/shared/Config.luau").read_text(encoding="utf-8")
        cls.spec = json.loads((GAME / "game.json").read_text(encoding="utf-8"))
        cls.furniture = cls.config.split("Config.Furniture = {",1)[1].split("\n}",1)[0]
        cls.postcards = cls.config.split("Config.Postcards = {",1)[1].split("\n}",1)[0]
        cls.server = (GAME / "src/server/Bootstrap.server.luau").read_text(encoding="utf-8")
        cls.world = (GAME / "src/server/Services/WorldBuilder.luau").read_text(encoding="utf-8")
        cls.client = (GAME / "src/client/Bootstrap.client.luau").read_text(encoding="utf-8")
        cls.profile = (GAME / "src/server/Services/ProfileStore.luau").read_text(encoding="utf-8")

    def test_exact_catalog_sizes_and_unique_ids(self):
        furniture = re.findall(r'\{id="(F\d{2})"', self.furniture)
        cards = re.findall(r'\{id="(P\d{2})"', self.postcards)
        self.assertEqual(furniture, [f"F{i:02d}" for i in range(1,61)])
        self.assertEqual(cards, [f"P{i:02d}" for i in range(1,19)])

    def test_every_postcard_has_a_three_step_accessible_sequence(self):
        sequences = re.findall(r'sequence=\{([0-3]),([0-3]),([0-3])\}', self.postcards)
        self.assertEqual(len(sequences),18)
        self.assertTrue(all(len(sequence)==3 for sequence in sequences))

    def test_walk_animates_the_world_from_the_server(self):
        self.assertIn("function WorldBuilder.AnimateWorld", self.world)
        self.assertIn("basePivot=model:GetPivot()", self.world)
        self.assertIn("WorldBuilder.AnimateWorld(worldInstance,walkProgress)", self.server)

    def test_all_levels_and_route_variants_are_declared(self):
        levels = self.config.split("Config.Levels = {",1)[1].split("\n}",1)[0]
        routes = self.config.split("Config.Routes = {",1)[1].split("\n}",1)[0]
        self.assertEqual(len(re.findall(r'^\s*\[\d\]=\{id="L\d"',levels,re.M)),8)
        self.assertEqual(len(re.findall(r'^\s*\[\d\]=\{',routes,re.M)),3)
        self.assertIn("length = 240",self.config)

    def test_all_spec_requirements_are_traceable_and_features_explicit(self):
        self.assertEqual([r["id"] for r in self.spec["requirements"]],[f"R{i:02d}" for i in range(1,19)])
        self.assertEqual(set(self.spec["features"]),{"movil","multijugador","persistencia","compras"})
        self.assertTrue(all(type(v) is bool for v in self.spec["features"].values()))

    def test_tutorial_is_ordered_and_skip_is_safe(self):
        self.assertIn("TUTORIAL_RING",self.server)
        self.assertIn("TUTORIAL_BOARD",self.server)
        self.assertIn('profile.tutorial.stage=="RING"',self.server)
        self.assertIn('profile.tutorial.stage~="RING"',self.server)
        self.assertIn('action=="SkipGuide"',self.server)
        self.assertIn("Guide_Ring",self.world)
        self.assertIn("Guide_Board",self.world)

    def test_unfinished_tutorial_recovers_after_exploration(self):
        self.assertIn('profile.tutorial.stage~="RING"',self.server)
        self.assertIn("local tutorialStage=",self.world)
        self.assertIn('if not hasLamp and tutorialStage=="RING" then',self.world)
        self.assertIn("elseif not hasLamp then",self.world)
        self.assertIn('data.tutorial=="EXPLORING"',self.client)
        self.assertNotIn('profile.tutorial.stage=profile.tutorial.stage=="START" and "EXPLORING"',self.server)

    def test_walking_house_carries_owner_and_has_upper_floor_access(self):
        self.assertIn("home.model:PivotTo",self.world)
        self.assertIn("Instance.new(\"TrussPart\")",self.world)
        self.assertIn("root.CFrame=root.CFrame+delta",self.server)

    def test_server_payouts_and_profile_validation_match_safe_bounds(self):
        for total in ("[1]={T=5},[2]={T=5}","[3]={R=3},[4]={R=4}","[5]={V=2},[6]={V=2}","[7]={T=3},[8]={R=3,V=4}"):
            self.assertIn(total,self.server)
        domain=(GAME / "src/shared/Domain.luau").read_text(encoding="utf-8")
        self.assertIn("buttons=math.min(count+4,12)",domain)
        self.assertIn("local buttons=0",domain)
        self.assertIn("elseif manual and hasNewCard then",domain)
        self.assertIn("buttons=Config.Cycle.returnBonus",domain)
        self.assertIn("local function validProfile(value)",self.profile)
        self.assertIn("not validWhole(value.wallet[key],0,1000000000)",self.profile)

    def test_q016_card_only_and_empty_returns_are_distinct(self):
        domain=(GAME / "src/shared/Domain.luau").read_text(encoding="utf-8")
        contracts=(GAME / "tests/unit/Domain.spec.luau").read_text(encoding="utf-8")
        self.assertIn("elseif manual and hasNewCard then",domain)
        self.assertIn("settles Q016 postcard-only return",contracts)
        self.assertIn("settles Q016 empty return for zero buttons",contracts)

    def test_clean_shutdown_releases_profile_session(self):
        self.assertIn("local function releasePlayerProfile(player)",self.server)
        self.assertIn("Players.PlayerRemoving:Connect(function(player)",self.server)
        self.assertIn("game:BindToClose(function()",self.server)
        self.assertIn("local deadline=os.clock()+25",self.server)

    def test_q_matrix_has_exactly_68_pending_scenarios(self):
        with (GAME / "tests/cases.csv").open(encoding="utf-8",newline="") as stream:
            rows=list(csv.DictReader(stream))
        self.assertEqual([row["id"] for row in rows],[f"Q{i:03d}" for i in range(1,69)])
        self.assertTrue(all(row["status"]=="PENDING" for row in rows))

if __name__ == "__main__":
    unittest.main()
