iso=$(resolve_iso "try-in-vm [ISO_FILE | RESULT_DIR]" "$@")

vm="${XDG_STATE_HOME:-$HOME/.local/state}/flake2installer/iso-vm"
disk="$vm/disk.qcow2"
vars="$vm/vars.fd"
firmware="$(dirname "$(realpath "$(command -v qemu-system-x86_64)")")/../share/qemu"

mkdir -p "$vm"

[[ -e "$disk" ]] || qemu-img create -f qcow2 "$disk" 40G
[[ -e "$vars" ]] || install -m600 "$firmware/edk2-i386-vars.fd" "$vars"

display_args=()
if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
  display_args=(-display sdl)
elif [[ -n "${DISPLAY:-}" ]]; then
  display_args=(-display gtk)
fi

exec qemu-system-x86_64 \
  -machine q35,accel=kvm:tcg \
  -m 4096 -smp 4 \
  -drive if=pflash,format=raw,readonly=on,file="$firmware/edk2-x86_64-code.fd" \
  -drive if=pflash,format=raw,file="$vars" \
  -drive if=virtio,format=qcow2,file="$disk" \
  -cdrom "$iso" \
  -boot order=cd,menu=on \
  -nic user,model=virtio-net-pci \
  "${display_args[@]}"
