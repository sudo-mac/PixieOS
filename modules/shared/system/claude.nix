{
  pkgs,
  lib,
  inputs,
  ...
}:

{
  environment.systemPackages =
    with pkgs;
    [
      claude-code
      claude-monitor
      claude-mergetool
      claude-agent-acp
      claude-code-router
    ]
    # Claude Desktop (Linux only). The -fhs build lets MCP servers that
    # call npx, uvx or docker find them.
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      inputs.claude-desktop.packages.${stdenv.hostPlatform.system}.claude-desktop-fhs
    ];
}
