-- Pull in the wezterm API and build the config
local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Fonts & Look
config.hide_tab_bar_if_only_one_tab = true
config.window_background_opacity = 0.85
config.colors = {
	selection_bg = "#ffcc66",
	selection_fg = "#1e1e1e",
}
config.color_scheme = "DimmedMonokai"
config.font = wezterm.font("MesloLGS NF")
config.font_size = 14

config.keys = {
	{
		key = "d",
		mods = "SUPER",
		action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "d",
		mods = "SUPER|SHIFT",
		action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "Enter",
		mods = "CTRL|SHIFT",
		action = wezterm.action.TogglePaneZoomState,
	},
}

local is_macos = wezterm.target_triple:find("darwin") ~= nil

if is_macos then
	-- macOS: OPT must compose characters (e.g. OPT+5 = "["), so disable
	-- the default ALT+number bindings instead of using them for tabs.
	config.font_size = 16
	config.send_composed_key_when_left_alt_is_pressed = true
	config.send_composed_key_when_right_alt_is_pressed = true
	for i = 0, 9 do
		table.insert(config.keys, {
			key = tostring(i),
			mods = "ALT",
			action = wezterm.action.DisableDefaultAssignment,
		})
	end
else
	for i = 1, 9 do
		-- ALT + number to activate that tab
		table.insert(config.keys, {
			key = tostring(i),
			mods = "ALT",
			action = wezterm.action.ActivateTab(i - 1),
		})
	end
end

-- config.hyperlink_rules = wezterm.default_hyperlink_rules()
-- table.insert(config.hyperlink_rules, {
--  regex = [[\b([A-Z]{3,}-\d{1,4})\b]],
--  format = "https://COMPANY.atlassian.com/browse/$1",
-- })

return config
