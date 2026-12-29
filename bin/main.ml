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
  ((c : char) >= ('0' : char) && c <= '9')
  || (( && ) : bool -> bool -> bool)
       ((( >= ) : 'a -> 'a -> bool) (c : char) ('a' : char))
       ((c : char) <= 'f')
  || (c >= 'A' && c <= 'F' : bool)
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

let parse_rgb (raw : string) : (rgb, string) result =
  let inner : string = raw |> String.trim |> strip_rgb_wrapper in
  match split_components inner with
  | [ r_str; g_str; b_str ] ->
    (match parse_channel r_str, parse_channel g_str, parse_channel b_str with
     | Ok r, Ok g, Ok b -> Ok { r; g; b }
     | Error e, _, _ | _, Error e, _ | _, _, Error e -> Error e)
  | _ ->
    Error
      (Printf.sprintf "invalid rgb format '%s' (expected 3 numbers between 0-255)" raw)
;;

let format_rgb (color : rgb) : string =
  Printf.sprintf "#%02x%02x%02x" color.r color.g color.b
;;

let format_hex (color : rgb) : string =
  Printf.sprintf "rgb(%d, %d, %d)" color.r color.g color.b
;;

let detect_format raw =
  let trimmed : string = String.trim raw in
  let lower : string = String.lowercase_ascii trimmed in
  if String.length trimmed > 0 && trimmed.[0] = '#'
  then Hex
  else if
    (String.length lower >= 4 && String.sub lower 0 4 = "rgb(")
    || String.contains trimmed '.'
    || String.contains trimmed ' '
    || String.contains trimmed '\t'
  then Rgb
  else Hex
;;

let convert_color (mode : input_mode) (raw : string) : (string, string) result =
  let kind =
    match mode with
    | Auto -> detect_format raw
    | Explicit k -> k
  in
  match kind with
  | Hex -> Result.map format_rgb (parse_hex raw)
  | Rgb -> Result.map format_hex (parse_rgb raw)
;;

let parse_mode_string (s : string) : (input_mode, string) result =
  match String.lowercase_ascii s with
  | "auto" -> (Ok (Auto : input_mode) : (input_mode, 'a) result)
  | "hex" -> (Ok (Explicit Hex : input_mode) : (input_mode, 'a) result)
  | "rgb" -> (Ok (Explicit Rgb : input_mode) : (input_mode, 'a) result)
  | other ->
    Error (Printf.sprintf "unknown --from format '%s' (expected: auto, hex or rgb)" other)
;;

let parse_args (argv : string list) : (cli_options, string) result =
  let rec loop (mode : input_mode) (inputs : string list)
    : string list -> (cli_options, string) result
    =
    (function
      | [] -> Ok { mode; inputs = List.rev inputs; show_help = false }
      | ("-h" | "--help") :: _ -> Ok { mode; inputs = []; show_help = true }
      | ("--from" | "-f") :: value :: rest ->
        (match parse_mode_string value with
         | Ok new_mode -> (loop new_mode inputs rest : (cli_options, string) result)
         | Error msg -> Error msg)
      | [ ("--from" | "-f") ] ->
        Error "missing value for --from (expected: auto, hex, or rgb)"
      | arg :: rest when String.length arg >= 7 && String.sub arg 0 7 = "--from=" ->
        let value : string =
          (String.sub : string -> int -> int -> string)
            (arg : string)
            (7 : int)
            (let leng : int = ((String.length : string -> int) arg : int) in
             (( - ) : int -> int -> int) (leng : int) (7 : int))
        in
        (match parse_mode_string value with
         | Ok new_mode -> loop new_mode inputs rest
         | Error msg -> Error msg)
      | arg :: _ when String.length arg > 1 && arg.[0] = '-' ->
        Error (Printf.sprintf "unknown option '%s'. run with --help for usage." arg)
      | value :: rest -> loop mode (value :: inputs) rest)
  in
  loop (Auto : input_mode) ([] : string list) (argv : string list)
;;

let process_line (mode : input_mode) (line : string) : bool =
  let trimmed : string = String.trim line in
  if trimmed = ""
  then true
  else (
    match convert_color mode trimmed with
    | Ok converted ->
      print_endline converted;
      true
    | Error msg ->
      Printf.eprintf "error: %s\n%!" msg;
      false)
;;

let process_stdin (mode : input_mode) : bool =
  let rec loop (all_ok : bool) : bool =
    match input_line stdin with
    | line ->
      loop
        (all_ok
         &&
         let ok : bool = process_line mode line in
         ok)
    | exception End_of_file -> all_ok
  in
  loop true
;;

let process_list (mode : input_mode) (items : string list) : bool =
  (List.fold_left : ('acc -> 'a -> 'acc) -> 'acc -> 'a list -> 'acc)
    (fun (all_ok : bool) (item : string) : bool ->
       all_ok
       &&
       let ok : bool = process_line mode item in
       ok)
    true
    items
;;

let () : unit =
  let argv : string list =
    match (Array.to_list : 'a array -> 'a list) Sys.argv with
    | _ :: rest -> rest
    | [] -> ([] : string list)
  in
  match parse_args argv with
  | Error msg ->
    Printf.eprintf "Error: %s\n%!" msg;
    exit 1
  | Ok opts when opts.show_help -> print_endline usage_text
  | Ok opts ->
    let all_ok =
      match opts.inputs with
      | [] | [ "-" ] -> process_stdin opts.mode
      | items -> process_list opts.mode items
    in
    if not all_ok then exit 1
;;
