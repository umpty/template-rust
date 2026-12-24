#![forbid(unsafe_code)]

use std::io;
use std::process::ExitCode;

use template_rust::{exit_code, run};

fn main() -> ExitCode {
    let result = run(&mut io::stdout().lock());
    ExitCode::from(exit_code(&result, &mut io::stderr()))
}
