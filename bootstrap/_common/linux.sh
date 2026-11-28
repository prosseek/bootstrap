# linux.sh - Linux-only helpers: linux_type.
# Loaded by lib.sh on Linux only (needs core.sh). Do not run it, and do not source it directly: source lib.sh.

# linux_type: which kind of Linux machine this is, from the host name. Prints one word:
#   rasp       Raspberry Pi            host name starts with "rasp"      (rasp5-2)
#   macbuntu   Ubuntu on a MacBook     host name starts with "macbuntu"  (notebook)
#   macb       Ubuntu on a Mac server  host name starts with "macb"      (server)
#   unknown    anything else
# macbuntu must be checked before macb: "macbuntu" also starts with "macb".
#
# Kept simple on purpose: only the host name is used.
#   - uname -s is "Linux" on every Linux kernel (Pi OS, Ubuntu, WSL2 too), so it cannot tell them apart.
#   - A host name that matches none of the patterns (e.g. the default "ubuntu" of a fresh install)
#     gives "unknown". Set the host name first.
# If this is not enough later:
#   - distribution:  . /etc/os-release; echo "$ID"     (ubuntu, debian, raspbian ...)
#   - Raspberry Pi hardware (even with Ubuntu on it):  /proc/device-tree/model
#     starts with "Raspberry Pi"
#   - WSL2:  uname -r contains "microsoft"
#
# Example:
#   case "$(linux_type)" in
#       rasp)     ... ;;
#       macbuntu) ... ;;
#       macb)     ... ;;
#       *)        echo "unknown machine: $(hostname -s)" >&2 ;;
#   esac
linux_type() {
    case "$(hostname -s)" in
        rasp*)     echo rasp ;;
        macbuntu*) echo macbuntu ;;
        macb*)     echo macb ;;
        *)         echo unknown ;;
    esac
}
