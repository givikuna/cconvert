{
  languages.ocaml = {
    enable = true;
    lsp.enable = true;
  };

  scripts = {
    cconvert-build.exec = "dune build";
    cconvert-dev.exec = ''dune exec cconvert -- "$@"'';
    cconvert-fmt.exec = "dune fmt";
  };

  enterShell = ''
    echo "commands: build | dev '#f0a' | echo 'rgb(255, 0, 170)' | dev"
  '';
}
