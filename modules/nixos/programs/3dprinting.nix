{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Slicers
    orca-slicer
    # Clang 23 rejects Eigen expression arguments in PrusaSlicer 2.9.8.
    (
      if prusa-slicer.version == "2.9.8" then
        prusa-slicer.override { clangStdenv = llvmPackages_21.stdenv; }
      else
        prusa-slicer
    )
  ];
}
