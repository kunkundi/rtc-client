-- dependencies.lua — Third-party dependency configuration for rtc-client.

add_requires("imgui v1.92.6", {configs = {opengl3 = true, sdl3 = true}})
add_requires("asio 1.32.0")
add_requires("nanopb 0.4.9", {configs = {generator = true}})

-- vtsrtc.dll already contains: webrtc, spdlog, Simple-Web-Server, Simple-WebSocket-Server, openssl.
-- The client only needs the public C API header (c_rtc.h).

function rtc_client_add_json_config()
    add_includedirs(path.join(os.projectdir(), "third_party", "json", "include"))
end
