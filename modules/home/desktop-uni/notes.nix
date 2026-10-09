{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    obsidian
    trilium-desktop
    glow
    basalt
    p3x-onenote
    todoist
    todoist-electron
    #nb
    #w3m # nb browse requirement
    xournalpp
  ];

}
