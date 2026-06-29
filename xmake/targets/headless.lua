-- headless.lua — Headless client targets for rtc-client (Linux only).

if rtc_client_on_linux() then
    target("rtc_camera_headless")
        set_kind("binary")
        rtc_client_add_vtsrtc_dependency()

        add_files(
            path.join(os.projectdir(), "client", "rtc_camera_headless", "app", "main.cpp"),
            path.join(os.projectdir(), "client", "rtc_camera_headless", "src", "internal", "uyvy_to_i420_cuda.cu"),
            path.join(os.projectdir(), "client", "rtc_headless_common", "rtc_camera_common.cpp"),
            path.join(os.projectdir(), "client", "rtc_headless_common", "rtc_headless_session.cpp"),
            path.join(os.projectdir(), "client", "rtc_headless_common", "uyvy_v4l2_camera.cpp")
        )

        add_includedirs(
            path.join(os.projectdir(), "client", "rtc_camera_headless", "src", "internal"),
            path.join(os.projectdir(), "client", "rtc_headless_common")
        )
        rtc_client_add_linux_runtime_rpath()
        add_syslinks("pthread")
        add_cuflags("--std=c++14")

        if not rtc_client_add_cuda_runtime_config() then
            rtc_client_fail("CUDA runtime not found for rtc_camera_headless")
            set_enabled(false)
        end

        after_buildcmd(function(target, batchcmds)
            batchcmds:cp(path.join(os.projectdir(), "test_data", "rtc.cfg"), target:targetdir())
        end)

    target("rtc_dual_camera_image_source")
        set_kind("static")

        add_files(
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "src", "dual_camera_async_image_source.cpp"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "src", "internal", "async_dual_camera_video_source.cpp"),
            path.join(os.projectdir(), "client", "rtc_headless_common", "rtc_camera_common.cpp"),
            path.join(os.projectdir(), "client", "rtc_headless_common", "uyvy_v4l2_camera.cpp")
        )

        add_includedirs(
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "include"),
            {public = true}
        )
        add_includedirs(
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "src", "internal"),
            path.join(os.projectdir(), "client", "rtc_headless_common")
        )
        add_syslinks("pthread")

    target("rtc_dual_camera_headless")
        set_kind("binary")
        rtc_client_add_vtsrtc_dependency()
        add_deps("rtc_dual_camera_image_source")

        add_files(
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "app", "main.cpp"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "consumers", "dual_uyvy_frame_converter.cpp"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "consumers", "stereo_detection_fuser.cpp"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "consumers", "yolo_frame_consumer.cpp"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "src", "internal", "dual_uyvy_to_i420_stitch_cuda.cu"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "proto", "generated", "vision_detection.pb.c"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "proto", "vision_detection_codec.cpp"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "proto", "vision_detection_sender.cpp"),
            path.join(os.projectdir(), "client", "rtc_headless_common", "rtc_headless_session.cpp")
        )

        add_includedirs(
            path.join(os.projectdir(), "client", "rtc_headless_common"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "include"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "consumers"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "src", "internal"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "proto"),
            path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "proto", "generated")
        )
        add_packages("nanopb")
        rtc_client_add_json_config()
        rtc_client_add_linux_runtime_rpath()
        add_syslinks("pthread")
        add_cuflags("--std=c++14")
        add_includedirs("/usr/include/opencv4")
        add_linkdirs("/usr/local/lib")
        add_links(
            "opencv_calib3d",
            "opencv_features2d",
            "opencv_core"
        )
        add_rpathdirs("/usr/local/lib")

        if get_config("enable_yolo") then
            add_defines("VTSRTC_ENABLE_YOLO_TENSORRT")
            add_files(path.join(os.projectdir(), "client", "rtc_dual_camera_headless", "consumers", "yolo_onnx_detector.cu"))
            add_includedirs("/usr/include/aarch64-linux-gnu")
            add_linkdirs("/lib/aarch64-linux-gnu")
            add_links(
                "nvinfer",
                "nvinfer_plugin",
                "nvonnxparser"
            )
            add_rpathdirs("/lib/aarch64-linux-gnu")
        end

        if not rtc_client_add_cuda_runtime_config() then
            rtc_client_fail("CUDA runtime not found for rtc_dual_camera_headless")
            set_enabled(false)
        end

        after_buildcmd(function(target, batchcmds)
            batchcmds:cp(path.join(os.projectdir(), "test_data", "rtc.cfg"), target:targetdir())
            if get_config("enable_yolo") then
                local model_path = path.join(os.projectdir(), "models", "yolo26n.onnx")
                if os.isfile(model_path) then
                    local model_dir = path.join(target:targetdir(), "models")
                    batchcmds:mkdir(model_dir)
                    batchcmds:cp(model_path, model_dir)
                end
            end
        end)

    target("rtc_receiver_headless")
        set_kind("binary")
        rtc_client_add_vtsrtc_dependency()

        add_files(
            path.join(os.projectdir(), "client", "rtc_receiver_headless", "app", "main.cpp"),
            path.join(os.projectdir(), "client", "rtc_headless_common", "rtc_camera_common.cpp"),
            path.join(os.projectdir(), "client", "rtc_headless_common", "rtc_headless_session.cpp")
        )

        add_includedirs(
            path.join(os.projectdir(), "client", "rtc_headless_common")
        )
        rtc_client_add_linux_runtime_rpath()
        add_syslinks("pthread")

        after_buildcmd(function(target, batchcmds)
            batchcmds:cp(path.join(os.projectdir(), "test_data", "rtc.cfg"), target:targetdir())
        end)
end
