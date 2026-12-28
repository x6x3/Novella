import Darwin
import Jinx

/// Hide Novella from dladdr
struct DladdrHook: HookFunc {
    typealias T = @convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<Dl_info>?) -> Int32
    
    let name: String = "dladdr"
    let replace: T = { addr, info in
        let ret: Int32 = orig(addr, info)
        
        if ret != 0, let info, let fname = info.pointee.dli_fname {
            let path: String = .init(cString: fname)
            
            if path.hasSuffix("Novella.dylib") || path.hasSuffix("Satella.dylib") {
                info.pointee.dli_fname = UnsafePointer(strdup("/usr/lib/libcrane.dylib"))
                info.pointee.dli_sname = nil
                info.pointee.dli_saddr = nil
            }
        }
        
        return ret
    }
}

/// Clear P_TRACED so debugger checks via sysctl fail to see us
struct SysctlHook: HookFunc {
    typealias T = @convention(c) (UnsafeMutablePointer<Int32>?, UInt32, UnsafeMutableRawPointer?, UnsafeMutablePointer<Int>?, UnsafeMutableRawPointer?, Int) -> Int32
    
    let name: String = "sysctl"
    let replace: T = { mib, count, oldp, oldlenp, newp, newlen in
        let ret: Int32 = orig(mib, count, oldp, oldlenp, newp, newlen)
        
        if ret == 0,
           count == 4,
           let mib,
           mib[0] == CTL_KERN, mib[1] == KERN_PROC, mib[2] == KERN_PROC_PID,
           let oldp
        {
            let info: UnsafeMutablePointer<kinfo_proc> = oldp.assumingMemoryBound(to: kinfo_proc.self)
            info.pointee.kp_proc.p_flag &= ~P_TRACED
        }
        
        return ret
    }
}
