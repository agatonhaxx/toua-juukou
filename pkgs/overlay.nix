final: prev: {
  # `import` rather than `callPackage`: this is a set of pins, not a package, and
  # callPackage would decorate it with `override`/`overrideDerivation` — two
  # attributes that anything walking the set would read as extensions.
  chromium-extensions = import ./chromium-extensions.nix { inherit (final) fetchurl; };
  flow = final.callPackage ./flow/package.nix { };
  mouse-wheel-debounce = final.callPackage ./mouse-wheel-debounce/package.nix { };

  # Radicale re-serializes every item in a collection PUT, and vobject 0.9.9
  # cannot write back a vCard property spelled `ENCODING=BASE64`; see the
  # patch. Only Radicale takes the patched scope: the override is on the
  # interpreter it is built against, not on the top-level Python packages.
  radicale = prev.radicale.override {
    python3 = prev.python3.override {
      packageOverrides = _pythonSelf: pythonSuper: {
        vobject = pythonSuper.vobject.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./vobject-encoding-base64.patch ];
        });
      };
    };
  };
}
