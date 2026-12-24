"""SELinux, sysctl, and the user's libvirt group"""

from io import StringIO

from pyinfra import host
from pyinfra.facts.server import Command
from pyinfra.operations import files, server

from deploy.tasks.common.facts import host_vars
from deploy.tasks.system.common import sysctl

SYSCTL = {
    # Buffer size for HTTP/3 performance in caddy
    # https://github.com/quic-go/quic-go/wiki/UDP-Buffer-Sizes
    "net.core.rmem_max": 7500000,
    "net.core.wmem_max": 7500000,
    # inotify watches for Jellyfin
    # https://jellyfin.org/docs/general/administration/troubleshooting.html#real-time-monitoring
    "fs.inotify.max_user_instances": 512,
    "fs.inotify.max_user_watches": 524288,
}

# OpenSSH 10.1+ puts the socket of a forwarded ssh-agent in ~/.ssh/agent, and sshd-session
# walks that path from /home, a symlink to /var/home (home_root_t) on ostree. The policy
# doesn't let it read that, so forwarding silently fails: "agent_listener_user: failed to
# create agent socket parent directory", with an AVC denial in the journal. Drop this
# once selinux-policy allows it. Further denials after this one go in the same rule list
SSHD_AGENT_MODULE = "sshd-agent-home"
SSHD_AGENT_CIL = "(allow sshd_session_t home_root_t (dir (read)))\n"


def deploy():
    for key, value in {"SELINUX": "enforcing", "SELINUXTYPE": "targeted"}.items():
        files.line(
            name=f"SELinux config {key}",
            path="/etc/selinux/config",
            line=f"^{key}=.*$",
            replace=f"{key}={value}",
            _sudo=True,
        )
    # Only from permissive: a disabled SELinux needs the reboot (ansible only warned)
    if host.get_fact(Command, "getenforce") == "Permissive":
        server.shell(name="Enforce SELinux", commands=["setenforce 1"], _sudo=True)

    # A CIL module installs without checkmodule. The file is only the source, semodule
    # keeps its own copy, so it is also installed when the module is missing
    cil = f"/usr/local/share/selinux/{SSHD_AGENT_MODULE}.cil"
    policy = files.put(
        name="SELinux module source: ssh-agent forwarding socket",
        src=StringIO(SSHD_AGENT_CIL),
        dest=cil,
        mode="644",
        _sudo=True,
    )
    installed = host.get_fact(
        Command,
        f"semodule -l | grep -qxE '{SSHD_AGENT_MODULE}(\\s.*)?' && echo yes || true",
        _sudo=True,
    )
    server.shell(
        name="Install the SELinux module for ssh-agent forwarding",
        commands=[f"semodule -i {cil}"],
        _sudo=True,
        _if=lambda: policy.did_change() or installed != "yes",
    )

    for key, value in SYSCTL.items():
        sysctl(f"sysctl {key}", key, value)

    server.user(
        name="Add the user to the libvirt group",
        user=host_vars()["host"]["user"],
        groups=["libvirt"],
        append=True,
        # Like ansible's user module, which never touched the home directory
        ensure_home=False,
        _sudo=True,
    )
