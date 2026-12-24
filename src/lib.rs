#![forbid(unsafe_code)]

use std::io::{self, Write};

pub fn greet(name: &str) -> String {
    format!("hello, {name}")
}

pub fn run(out: &mut impl Write) -> io::Result<()> {
    writeln!(out, "{}", greet("world"))
}

pub fn exit_code(result: &io::Result<()>, err: &mut impl Write) -> u8 {
    match result {
        Err(error) if error.kind() != io::ErrorKind::BrokenPipe => {
            _ = writeln!(err, "template-rust: {error}");
            1
        }
        _ => 0,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn greets() {
        assert_eq!(greet("world"), "hello, world");
    }

    #[test]
    fn writes_greeting() {
        let mut out = Vec::new();
        run(&mut out).unwrap();
        assert_eq!(out, b"hello, world\n");
    }

    #[test]
    fn reports_failed_output() {
        let mut full = [0_u8; 0];
        let error = run(&mut full.as_mut_slice()).unwrap_err();
        assert_eq!(error.kind(), io::ErrorKind::WriteZero);
    }
    #[test]
    fn a_closed_pipe_is_the_end_of_output() {
        for (kind, code, message) in [
            (io::ErrorKind::BrokenPipe, 0, ""),
            (
                io::ErrorKind::StorageFull,
                1,
                "template-rust: no storage space\n",
            ),
        ] {
            let mut err = Vec::new();
            assert_eq!(exit_code(&Err(kind.into()), &mut err), code);
            assert_eq!(String::from_utf8_lossy(&err), message);
        }
    }
}
