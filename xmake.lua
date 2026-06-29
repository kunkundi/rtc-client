set_project("rtc-client")
set_version("0.1.0")

includes("@builtin/check")

add_rules("mode.debug", "mode.release")
set_languages("cxx14")

includes("xmake/platform.lua")
rtc_client_configure_targetdir()

includes("xmake/options.lua")
includes("xmake/dependencies.lua")
includes("xmake/encoders.lua")
includes("xmake/yolo.lua")

includes("xmake/targets/p2p_imgui.lua")
includes("xmake/targets/headless.lua")
