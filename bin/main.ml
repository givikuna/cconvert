type format_kind =
  | Hex
  | Rgb

type input_mode =
  | Auto
  | Explicit of format_kind

type rgb =
  { r : int
  ; g : int
  ; b : int
  }

type cli_options =
  { mode : input_mode
  ; inputs : string list
  ; show_help : bool
  }

let usage_text =
  {|Usage: cconvert [--from auto|hex|rgb] [Color ...]

  Options:
    -f, --from <auto|hex|rgb>   Set input format (default: auto)
    -h, --help                  Show this help message again|}
;;

let is_hex_char c =
  (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')
;;

let is_digit c = c >= '0' && c <= '9'
