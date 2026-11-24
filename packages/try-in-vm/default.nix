{
  coreutils,
  qemu,
  writeShellApplication,
}:
writeShellApplication {
  name = "try-in-vm";
  runtimeInputs = [
    coreutils
    qemu
  ];
  text = ''
    ${builtins.readFile ../lib/resolve-iso.sh}
    ${builtins.readFile ./try-in-vm.sh}
  '';
  meta.description = "Boot a built NixOS installer ISO in a QEMU VM";
}
