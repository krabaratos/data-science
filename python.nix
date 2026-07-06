{ config, pkgs, ... }:

{
  # Enable MySQL Background Server Service
  services.mysql = {
    enable = true;
    package = pkgs.mariadb; # Drop-in MySQL replacement optimized for NixOS
  };

  # Add user permissions for MySQL
  users.users.manish.extraGroups = [ "mysql" ];

  # Data Science & Database Packages
  environment.systemPackages = with pkgs; [
    conda                                  # Package manager
    python3                                # System Python Engine
    jupyter                                # Desktop launcher menu integrations
    mariadb                                # Command line MySQL client management utilities
    python3Packages.mysql-connector        # SQL Driver
    python3Packages.pandas                 # Dataset operations library
    python3Packages.ipympl                 # Interactive plots inside VS Code
    python3Packages.notebook               # Classic Jupyter Notebook server
    python3Packages.ipykernel              # Kernel integration for VS Code
    gcc                                    # Provides libstdc++.so.6 runtime

    # Jupyter Custom Launcher App
    (let
      jupyterLauncher = pkgs.writeShellScriptBin "launch-jupyter-app" ''
        nohup ${pkgs.python3Packages.jupyterlab}/bin/jupyter-lab --browser="brave --app=%s" > /dev/null 2>&1 &
      '';
    in
    pkgs.makeDesktopItem {
      name = "jupyter-lab-app";
      desktopName = "JupyterLab App";
      exec = "${jupyterLauncher}/bin/launch-jupyter-app";
      # Extracting the official SVG logo directly from the jupyterlab package
      icon = "jupyterlab";
      categories = [ "Development" ];
    })
  ];
}
