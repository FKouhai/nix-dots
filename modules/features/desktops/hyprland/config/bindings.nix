{ lib, ... }:
let
  mk = keys: dsp: {
    _args = [
      keys
      (lib.generators.mkLuaInline dsp)
    ];
  };
  mkO = keys: dsp: opts: {
    _args = [
      keys
      (lib.generators.mkLuaInline dsp)
      opts
    ];
  };
  exec = cmd: "hl.dsp.exec_cmd(\"${cmd}\")";
  focus = dir: "hl.dsp.focus({ direction = \"${dir}\" })";
  wMove = dir: "hl.dsp.window.move({ direction = \"${dir}\" })";
  wsSwitch = ws: "hl.dsp.focus({ workspace = ${ws} })";
  wsMoveTo = ws: "hl.dsp.window.move({ workspace = ${ws} })";
  global = name: "hl.dsp.global(\"${name}\")";
in
{
  bind = [
    (mk "SUPER + RETURN" (exec "kitty"))
    (mk "SUPER + W" (exec "helium"))
    (mk "SUPER + C" (exec "cider-2"))
    (mk "SUPER + Q" "hl.dsp.window.close()")
    (mk "SUPER + M" "hl.dsp.exit()")
    (mk "SUPER + E" (exec "luciole"))
    (mk "SUPER + V" "hl.dsp.window.float()")
    (mkO "SUPER + equal" "hl.dsp.window.resize({ x = 50, y = 0, relative = true })" {
      repeating = true;
    })
    (mkO "SUPER + SHIFT + equal" "hl.dsp.window.resize({ x = 50, y = 0, relative = true })" {
      repeating = true;
    })
    (mkO "SUPER + minus" "hl.dsp.window.resize({ x = -50, y = 0, relative = true })" {
      repeating = true;
    })
    (mk "SUPER + SHIFT + Y" "function() if hl.get_config([[general.layout]]) == [[scrolling]] then hl.config({ general = { layout = [[dwindle]] } }) else hl.config({ general = { layout = [[scrolling]] } }) end end")
    (mk "SUPER + D" (exec "vesktop"))
    (mk "SUPER + H" (focus "l"))
    (mk "SUPER + L" (focus "r"))
    (mk "SUPER + K" (focus "u"))
    (mk "SUPER + J" (focus "d"))
    (mk "SUPER + SHIFT + H" (wMove "l"))
    (mk "SUPER + SHIFT + L" (wMove "r"))
    (mk "SUPER + SHIFT + K" (wMove "u"))
    (mk "SUPER + SHIFT + J" (wMove "d"))
    (mk "SUPER + mouse_down" (wsSwitch "\"e+1\""))
    (mk "SUPER + mouse_up" (wsSwitch "\"e-1\""))
    (mk "XF86AudioRaiseVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"))
    (mk "XF86AudioLowerVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
    (mkO "SUPER + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
    (mkO "SUPER + mouse:273" "hl.dsp.window.resize()" { mouse = true; })
  ]
  ++ [
    (mk "SUPER + B" (exec "noctalia msg session lock"))
    (mk "SUPER + SHIFT + A" (exec "noctalia msg panel-open control-center audio"))
    (mk "SUPER + SHIFT + B" (exec "noctalia msg panel-open control-center bluetooth"))
    (mk "SUPER + P" (exec "noctalia msg panel-open clipboard"))
    (mk "SUPER + F" (exec "noctalia msg panel-toggle launcher"))
    (mk "SUPER + S" (exec "noctalia msg screenshot-region"))
    (mk "SUPER + SHIFT + R" (exec "noctalia msg panel-toggle session"))
    (mk "SUPER + X" (exec "noctalia msg settings-toggle"))
    (mk "SUPER + SHIFT + S" (exec "noctalia msg screenshot-region --annotate"))
    (mk "SUPER + O" (exec "obs"))
    (mk "SUPER + SHIFT + N" (exec "pkill -x hyprsunset || hyprsunset -t 3700 &"))
    (mk "SUPER + N" (exec "noctalia msg panel-open control-center notifications"))
    (mk "SUPER + SHIFT + W" (exec "noctalia msg panel-open wallpaper"))
    (mk "SUPER + SHIFT + C" (exec "noctalia msg panel-open control-center"))
  ]
  ++ (builtins.concatLists (
    builtins.genList (
      i:
      let
        ws = i + 1;
      in
      [
        (mk "SUPER + code:1${toString i}" (wsSwitch (toString ws)))
        (mk "SUPER + SHIFT + code:1${toString i}" (wsMoveTo (toString ws)))
      ]
    ) 9
  ));
}
