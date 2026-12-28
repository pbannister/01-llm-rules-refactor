"""Network guard for disposable Linux children running trusted evaluation tools."""
import ctypes
import errno


def block_network():
    # Apply in a single-threaded parent's preexec_fn, with no inherited sockets.
    lib = ctypes.CDLL('libseccomp.so.2')
    lib.seccomp_init.restype = ctypes.c_void_p
    ctx = ctypes.c_void_p(lib.seccomp_init(0x7fff0000))  # SCMP_ACT_ALLOW
    if not ctx:
        raise RuntimeError('seccomp unavailable')
    for name in (b'connect', b'sendto', b'sendmsg', b'sendmmsg', b'io_uring_setup'):
        nr = lib.seccomp_syscall_resolve_name(name)
        if nr < 0 or lib.seccomp_rule_add(ctx, 0x50000 | errno.EPERM, nr, 0):
            raise RuntimeError('cannot restrict networking')
    if lib.seccomp_load(ctx):
        raise RuntimeError('cannot load network restrictions')
