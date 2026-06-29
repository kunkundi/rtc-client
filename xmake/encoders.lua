-- encoders.lua — CUDA / codec helpers for rtc-client.
-- Adapted from rtc-solutions/xmake/encoders.lua.

function rtc_client_add_cuda_runtime_config()
    local cuda_path = os.getenv("CUDA_PATH")
    if not cuda_path then
        return rtc_client_fail("CUDA_PATH environment variable not set")
    end

    local cuda_include = path.join(cuda_path, "include")
    if not os.isdir(cuda_include) then
        return rtc_client_fail("CUDA include directory not found: %s", cuda_include)
    end

    add_includedirs(cuda_include)
    add_defines("VTSRTC_HAS_CUDA_RUNTIME=1")

    if rtc_client_on_windows() then
        local cuda_lib = path.join(cuda_path, "lib", "x64")
        add_linkdirs(cuda_lib)
        add_links("cudart_static", "cuda")
    else
        local cuda_lib = path.join(cuda_path, "lib64")
        add_linkdirs(cuda_lib)
        add_links("cudart_static", "cuda")
        add_syslinks("dl", "rt")
    end

    return true
end

function rtc_client_add_cuda_driver_config()
    local cuda_path = os.getenv("CUDA_PATH")
    if not cuda_path then
        return false
    end

    local cuda_include = path.join(cuda_path, "include")
    if not os.isdir(cuda_include) then
        return false
    end

    add_includedirs(cuda_include)
    add_defines("VTSRTC_HAS_CUDA_DRIVER=1")

    if rtc_client_on_windows() then
        local cuda_lib = path.join(cuda_path, "lib", "x64")
        add_linkdirs(cuda_lib)
        add_links("cuda")
    else
        local cuda_lib = path.join(cuda_path, "lib64")
        add_linkdirs(cuda_lib)
        add_links("cuda")
    end

    return true
end

function rtc_client_add_nvcodec_config()
    local sdk_root = path.join(os.projectdir(), "..", "rtc-solutions", "third_party", "Video_Codec_SDK_11.0.10")
    add_includedirs(
        path.join(sdk_root, "Interface"),
        path.join(sdk_root, "Samples", "NvCodec"),
        path.join(sdk_root, "Samples", "Utils")
    )

    if rtc_client_on_windows() then
        add_linkdirs(path.join(sdk_root, "Lib", "x64"))
        add_links("nvcuvid", "nvencodeapi")
        add_syslinks("delayimp")
        add_ldflags(
            "/DELAYLOAD:nvcuda.dll",
            "/DELAYLOAD:nvcuvid.dll",
            "/DELAYLOAD:nvEncodeAPI64.dll",
            {force = true}
        )
    elseif rtc_client_on_linux() then
        local arch_dir = rtc_client_is_aarch64_arch() and "aarch64" or "x86_64"
        add_linkdirs(path.join(sdk_root, "Lib", "linux", "stubs", arch_dir))
        add_links("nvcuvid", "nvidia-encode")
    else
        return rtc_client_fail("unsupported platform for NvCodec")
    end
end
