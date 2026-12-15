-- Solo lectura, datamodel Client. Requiere también una captura para evaluar la composición.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsRunning() and run:IsClient(), "Se necesita Client en Play")
local player = game:GetService("Players").LocalPlayer
local gui = assert(player:FindFirstChildOfClass("PlayerGui"), "Falta PlayerGui")
local screen = assert(gui:FindFirstChild("TFLGardenHUD"), "HUD ausente")
local panel = assert(screen:FindFirstChild("Round"), "Panel ausente")
local camera = assert(workspace.CurrentCamera, "Falta cámara")
local size = camera.ViewportSize
local pos, extent = panel.AbsolutePosition, panel.AbsoluteSize
return {
	screenEnabled = screen.Enabled,
	panelVisible = panel.Visible,
	viewport = { size.X, size.Y },
	bounds = { pos.X, pos.Y, extent.X, extent.Y },
	inside = pos.X >= 0 and pos.Y >= 0 and pos.X + extent.X <= size.X and pos.Y + extent.Y <= size.Y,
	goal = panel.Goal.Text,
	stats = panel.Stats.Text,
}
