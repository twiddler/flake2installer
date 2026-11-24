{
  coreutils,
  jq,
  util-linux,
  writeShellApplication,
}:
writeShellApplication {
  name = "burn";
  runtimeInputs = [
    coreutils
    jq
    util-linux
  ];
  text = ''
    ${builtins.readFile ../lib/resolve-iso.sh}
    ${builtins.readFile ./burn.sh}
  '';
  meta.description = "Flash a built NixOS installer ISO onto a USB drive";
}
