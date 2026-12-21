hl.on("hyprland.start", function()
  for _, cmd in ipairs({ "udiskie", "systemctl --user start kanshi.service", "avizo-service", "hyprpaper", "mako" }) do
    hl.exec_cmd(cmd)
  end
end)

hl.config({
  input = {
    kb_layout = "pl",
    follow_mouse = 0,
  },
  general = {
    gaps_out = 5,
    border_size = 0,
    resize_on_border = true,
  },
  cursor = { no_warps = true },
  decoration = {
    active_opacity = 0.95,
    inactive_opacity = 0.95,
    rounding = 8,
    blur = { size = 10, noise = 0, brightness = 0.6 },
    shadow = { enabled = false },
    dim_inactive = true,
    dim_strength = 0.1,
  },
  dwindle = { preserve_split = true },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
  },
  binds = { allow_workspace_cycles = true },
})

-- Animations
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
for leaf, a in pairs({
  windows = { 7, "myBezier" },
  windowsOut = { 7, "default", "popin 80%" },
  border = { 10, "default" },
  borderangle = { 8, "default" },
  fade = { 7, "default" },
  workspaces = { 6, "default" },
}) do
  hl.animation({ leaf = leaf, enabled = true, speed = a[1], bezier = a[2], style = a[3] })
end

-- Keybindings
local function main(k) return "SUPER + " .. k end
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

hl.bind(main("RETURN"), exec("alacritty"))
hl.bind(main("E"), exec("dolphin"))
hl.bind(main("SPACE"), exec("app-launcher"))
hl.bind(main("ESCAPE"), exec("wlogout"))
hl.bind(main("Q"), hl.dsp.window.close())
hl.bind(main("X"), hl.dsp.exit())
hl.bind(main("V"), hl.dsp.window.float({ action = "toggle" }))
hl.bind(main("F"), hl.dsp.window.fullscreen())
hl.bind(main("P"), hl.dsp.window.pseudo())
hl.bind("Print", exec('grim -g "$(slurp -d)" - | wl-copy -t "image/png"'))

-- Focus / move / resize (vim-like, shifted one key right)
for k, d in pairs({
  J = { "left", -10, 0 },
  SEMICOLON = { "right", 10, 0 },
  L = { "up", 0, -10 },
  K = { "down", 0, 10 },
}) do
  hl.bind(main(k), hl.dsp.focus({ direction = d[1] }))
  hl.bind(main("CTRL + " .. k), hl.dsp.window.move({ direction = d[1] }))
  hl.bind(main("SHIFT + " .. k), hl.dsp.window.resize({ x = d[2], y = d[3], relative = true }), { repeating = true })
end

-- Workspaces 1-10 (key 0 = 10)
for i = 1, 10 do
  hl.bind(main(i % 10), hl.dsp.focus({ workspace = i }))
  hl.bind(main("CTRL + " .. i % 10), hl.dsp.window.move({ workspace = i }))
end
hl.bind(main("BRACKETLEFT"), hl.dsp.focus({ workspace = "e-1" }))
hl.bind(main("BRACKETRIGHT"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(main("TAB"), hl.dsp.focus({ workspace = "e+1" }))

-- Mouse drag / resize
hl.bind(main("mouse:272"), hl.dsp.window.drag(), { mouse = true })
hl.bind(main("mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- Media keys
for k, cmd in pairs({
  XF86AudioLowerVolume = "volumectl -u down",
  XF86AudioRaiseVolume = "volumectl -u up",
  XF86MonBrightnessUp = "lightctl up",
  XF86MonBrightnessDown = "lightctl down",
}) do
  hl.bind(k, exec(cmd), { locked = true, repeating = true })
end
for k, cmd in pairs({
  XF86AudioMute = "volumectl toggle-mute",
  XF86AudioPlay = "playerctl play-pause",
  XF86AudioNext = "playerctl next",
  XF86AudioPrev = "playerctl previous",
}) do
  hl.bind(k, exec(cmd), { locked = true })
end
