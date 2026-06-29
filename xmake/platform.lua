-- platform.lua — Platform detection and helper functions for rtc-client.

local reported_failures = {}

function rtc_client_on_windows()
    return is_plat("windows") or is_host("windows")
end

function rtc_client_on_linux()
    return is_plat("linux") or is_host("linux")
end

function rtc_client_configure_targetdir()
    if rtc_client_on_windows() then
        set_targetdir("$(builddir)/runtime/$(mode)")
    else
        set_targetdir("$(builddir)/runtime")
    end
end

function rtc_client_fail(format, ...)
    local message = string.format(format, ...)
    if not reported_failures[message] then
        print("error: " .. message)
        reported_failures[message] = true
    end
    return nil
end

function rtc_client_get_bool_config(name, default)
    local value = get_config(name)
    if value == nil then
        return default
    end
    return value
end

function rtc_client_is_aarch64_arch()
    local arch = get_config("arch") or os.arch()
    return arch == "aarch64" or arch == "arm64"
end

function rtc_client_vtsrtc_lib_name()
    return rtc_client_is_aarch64_arch() and "vtsrtc_aarch64" or "vtsrtc"
end

function rtc_client_add_linux_runtime_rpath()
    if rtc_client_on_linux() then
        add_ldflags("-Wl,--disable-new-dtags", {force = true})
        add_rpathdirs("$ORIGIN")
    end
end

-- Always uses the pre-built vtsrtc library from lib/.
function rtc_client_add_vtsrtc_dependency()
    local lib_dir = path.join(os.projectdir(), "lib")
    local lib_name = rtc_client_vtsrtc_lib_name()
    local is_win = rtc_client_on_windows()

    add_linkdirs(lib_dir)
    add_links(lib_name)
    add_includedirs(path.join(os.projectdir(), "include"))

    after_buildcmd(function(target, batchcmds)
        local dll_src
        if is_win then
            dll_src = path.join(lib_dir, lib_name .. ".dll")
        else
            dll_src = path.join(lib_dir, "lib" .. lib_name .. ".so")
        end
        if os.isfile(dll_src) then
            batchcmds:cp(dll_src, target:targetdir())
        end
    end)
end
