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

let usage_text : string =
  {|Usage: cconvert [--from auto|hex|rgb] [Color ...]

  Options:
    -f, --from <auto|hex|rgb>   Set input format (default: auto)
    -h, --help                  Show this help message again|}
;;

let is_hex_char (c : char) : bool =
  (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')
;;

let is_digit (c : char) : bool = c >= '0' && c <= '9'
let hex_pair_to_int (pair : string) : int = int_of_string ("0x" ^ pair)

let expand_shorthand (s : string) : string =
  let r : string = String.make 2 s.[0]
  and g : string = String.make 2 s.[1]
  and b : string = String.make 2 s.[2] in
  r ^ g ^ b
;;

let parse_hex (raw : string) : (rgb, string) result =
  let trimmed : string = String.trim raw in
  let cleaned : string =
    if String.length trimmed > 0 && trimmed.[0] = '#'
    then String.sub trimmed 1 (String.length trimmed - 1)
    else trimmed
  in
  let normalized : (string, string) result =
    match String.length cleaned with
    | 3 -> Ok (expand_shorthand cleaned)
    | 6 -> Ok cleaned
    | _ -> Error (Printf.sprintf "invalid hex length in '%s (3 or 6 expected)" raw)
  in
  match normalized with
  | Error msg -> Error msg
  | Ok hex6 ->
    if not (String.for_all is_hex_char hex6)
    then Error (Printf.sprintf "invalid hex characters in '%s'" raw)
    else (
      let r : int = hex_pair_to_int (String.sub hex6 0 2)
      and g : int = hex_pair_to_int (String.sub hex6 2 2)
      and b : int = hex_pair_to_int (String.sub hex6 4 2) in
      Ok { r; g; b })
;;

let strip_rgb_wrapper (s : string) : string =
  let lower : string = String.lowercase_ascii s in
  let len : int = String.length lower in
  if len >= 5 && String.sub lower 0 4 = "rgb(" && lower.[len - 1] = ')'
  then String.sub s 4 (len - 5)
  else s
;;

let split_components (s : string) : string list =
  let replaced : string =
    String.map
      (fun (c : char) : char -> if c = '.' || c = '\t' then ' ' else c : char -> char)
      s
  in
  replaced
  |> String.split_on_char ' '
  |> List.filter (fun (part : string) : bool -> part <> "")
;;

let parse_channel (s : string) : (int, string) result =
  if String.length s > 0 && String.for_all is_digit s
  then (
    match int_of_string_opt s with
    | Some n when n >= 0 && n <= 255 -> Ok n
    | _ -> Error (Printf.sprintf "channel '%s' out of range (0-255)" s))
  else Error (Printf.sprintf "invalid RGB channel '%s' (need 0-255)" s)
;;
