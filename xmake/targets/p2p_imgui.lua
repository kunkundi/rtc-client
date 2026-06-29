-- p2p_imgui.lua — ImGui-based P2P client target for rtc-client.

target("p2p_imgui")
    set_kind("binary")
    rtc_client_add_vtsrtc_dependency()
    add_packages("imgui")

    add_files(
        path.join(os.projectdir(), "client", "p2p_imgui", "main.cpp"),
        path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "proto", "generated", "vision_detection.pb.c"),
        path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "proto", "vision_detection_codec.cpp")
    )

    add_includedirs(
        path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "proto"),
        path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "proto", "generated")
    )
    add_packages("nanopb")
    rtc_client_add_linux_runtime_rpath()
    if rtc_client_on_windows() then
        add_syslinks("opengl32")
    elseif rtc_client_on_linux() then
        add_syslinks("pthread", "GL", "dl", "asound")
    end

    if rtc_client_on_linux() then
        after_buildcmd(function(target, batchcmds)
            batchcmds:cp(path.join(os.projectdir(), "test_data", "rtc.cfg"), target:targetdir())
            batchcmds:cp(path.join(os.projectdir(), "..", "rtc-solutions", "test_data", "8k16bit.pcm"), target:targetdir())
            batchcmds:cp(path.join(os.projectdir(), "..", "rtc-solutions", "test_data", "zjlabs.yuv"), target:targetdir())
            batchcmds:cp(path.join(os.projectdir(), "..", "rtc-solutions", "test_data", "messagefile.txt"), target:targetdir())
        end)
    end
