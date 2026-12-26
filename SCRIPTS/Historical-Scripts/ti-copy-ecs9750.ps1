Start-Service TrustedInstaller -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500
$code = @'
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
public static class TiCopy {
  const uint TOKEN_ASSIGN_PRIMARY=0x1,TOKEN_DUPLICATE=0x2,TOKEN_QUERY=0x8;
  const uint PROCESS_QUERY_LIMITED_INFORMATION=0x1000;
  const int SecurityImpersonation=2,TokenPrimary=1;
  [StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)] public struct STARTUPINFO { public int cb; public string lpReserved; public string lpDesktop; public string lpTitle; public int dwX,dwY,dwXSize,dwYSize,dwXCountChars,dwYCountChars,dwFillAttribute,dwFlags; public short wShowWindow,cbReserved2; public IntPtr lpReserved2,hStdInput,hStdOutput,hStdError; }
  [StructLayout(LayoutKind.Sequential)] public struct PROCESS_INFORMATION { public IntPtr hProcess,hThread; public int dwProcessId,dwThreadId; }
  [DllImport("kernel32.dll",SetLastError=true)] static extern IntPtr OpenProcess(uint access,bool inherit,int pid);
  [DllImport("kernel32.dll",SetLastError=true)] static extern bool CloseHandle(IntPtr h);
  [DllImport("advapi32.dll",SetLastError=true)] static extern bool OpenProcessToken(IntPtr p,uint access,out IntPtr t);
  [DllImport("advapi32.dll",SetLastError=true)] static extern bool DuplicateTokenEx(IntPtr e,uint access,IntPtr attrs,int imp,int type,out IntPtr p);
  [DllImport("advapi32.dll",CharSet=CharSet.Unicode,SetLastError=true)] static extern bool CreateProcessAsUser(IntPtr token,string app,string cmd,IntPtr pa,IntPtr ta,bool inherit,uint flags,IntPtr env,string cwd,ref STARTUPINFO si,out PROCESS_INFORMATION pi);
  public static int Run(string command) {
    var ps=Process.GetProcessesByName("TrustedInstaller"); if(ps.Length==0) throw new Exception("TrustedInstaller not found");
    IntPtr hp=OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION,false,ps[0].Id); if(hp==IntPtr.Zero) throw new Exception("OpenProcess "+Marshal.GetLastWin32Error());
    IntPtr ht; if(!OpenProcessToken(hp,TOKEN_DUPLICATE|TOKEN_ASSIGN_PRIMARY|TOKEN_QUERY,out ht)) throw new Exception("OpenProcessToken "+Marshal.GetLastWin32Error());
    IntPtr dup; if(!DuplicateTokenEx(ht,0xF01FF,IntPtr.Zero,SecurityImpersonation,TokenPrimary,out dup)) throw new Exception("DuplicateTokenEx "+Marshal.GetLastWin32Error());
    var si=new STARTUPINFO(); si.cb=Marshal.SizeOf<STARTUPINFO>(); var pi=new PROCESS_INFORMATION(); string cmd="cmd.exe /c "+command;
    if(!CreateProcessAsUser(dup,null,cmd,IntPtr.Zero,IntPtr.Zero,false,0,IntPtr.Zero,"C:\\Windows\\System32",ref si,out pi)) throw new Exception("CreateProcessAsUser "+Marshal.GetLastWin32Error());
    var child=Process.GetProcessById(pi.dwProcessId); child.WaitForExit(); int rc=child.ExitCode; CloseHandle(pi.hThread); CloseHandle(pi.hProcess); CloseHandle(dup); CloseHandle(ht); CloseHandle(hp); return rc;
  }
}
'@
Add-Type -TypeDefinition $code
try {
  $rc = [TiCopy]::Run('robocopy C:\Temp\ecs9750 C:\Windows\Servicing\Packages *.mum /COPY:DAT /R:0 /W:0 /NFL /NDL /NJH /NJS')
  Set-Content -LiteralPath C:\Temp\ti-copy-result.txt -Value "rc=$rc"
} catch {
  Set-Content -LiteralPath C:\Temp\ti-copy-result.txt -Value ("ERR " + $_.Exception.Message)
}
