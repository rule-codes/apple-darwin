#if canImport(Darwin)
    import Apple_Darwin
    import Apple_Darwin_Kernel
    import Darwin
    import Darwin_Kernel_Shims

    extension Apple.Darwin.Kernel.Port.Name {

        func references(_ right: mach_port_right_t) -> UInt32? {
            var count: mach_port_urefs_t = 0
            let result = unsafe mach_port_get_refs(swift_mach_task_self(), rawValue, right, &count)
            return result == KERN_SUCCESS ? count : nil
        }
    }

#endif
