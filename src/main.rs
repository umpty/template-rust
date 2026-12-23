#![forbid(unsafe_code)]

use std::io;
use std::process::ExitCode;

use template_rust::run;

fn main() -> ExitCode {
    match run(&mut io::stdout().lock()) {
        Err(error) if error.kind() != io::ErrorKind::BrokenPipe => ExitCode::FAILURE,
        _ => ExitCode::SUCCESS,
    }
}
