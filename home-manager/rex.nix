{ inputs, ... }: {
  imports = [ inputs.rex.homeManagerModules.default ];

  programs.rex = {
    config = ''
      rex.bind("ctrl+h", "pane.focus.left")
      rex.bind("ctrl+j", "pane.focus.down")
      rex.bind("ctrl+k", "pane.focus.up")
      rex.bind("ctrl+l", "pane.focus.right")

      rex.bind("ctrl+shift+h", "pane.move.left")
      rex.bind("ctrl+shift+j", "pane.move.down")
      rex.bind("ctrl+shift+k", "pane.move.up")
      rex.bind("ctrl+shift+l", "pane.move.right")

      rex.bind("ctrl+shift+enter", "pane.split.right")
      rex.bind("ctrl+shift+'", "pane.split.down")
    '';
    enable = true;
  };
}
