#![forbid(unsafe_code)]

use std::io;
use std::process::ExitCode;

use template_rust::run;

fn main() -> ExitCode {
    let arguments: Vec<String> = std::env::args_os()
        .skip(1)
        .map(|argument| argument.to_string_lossy().into_owned())
        .collect();
    ExitCode::from(run(&arguments, &mut io::stdout().lock(), &mut io::stderr()))
}
