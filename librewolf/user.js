// ==========================================================================
// Pinkscale for LibreWolf
// Installed by ~/Pinkscale-Noctalia/bin/setup-librewolf
// Remove this block (or run uninstall.sh) to go back to stock LibreWolf.
// ==========================================================================
// >>> pinkscale-librewolf

// Load chrome/userChrome.css and chrome/userContent.css from the profile.
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Tabs share the title bar, so the chrome stays one continuous surface.
user_pref("browser.tabs.inTitlebar", 1);
user_pref("browser.tabs.drawInTitlebar", true);

// Compact toolbar density matches the 30 px Noctalia bar.
user_pref("browser.uidensity", 1);
user_pref("browser.compactmode.show", true);

// Dark pages, dark internal pages (about:preferences, about:config, ...).
user_pref("layout.css.prefers-color-scheme.content-override", 0);
user_pref("browser.theme.content-theme", 0);
user_pref("ui.systemUsesDarkTheme", 1);

// Keep the new tab page free of Firefox wallpaper prompts.
user_pref("browser.newtabpage.activity-stream.newtabWallpapers.enabled", false);
// <<< pinkscale-librewolf
