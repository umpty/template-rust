#![forbid(unsafe_code)]

use std::io::{self, Write};

pub fn greet(name: &str) -> String {
    format!("hello, {name}")
}

pub fn run(out: &mut impl Write) -> io::Result<()> {
    writeln!(out, "{}", greet("world"))
}

#[cfg(test)]
mod tests {
    use super::*;

    struct Closed;

    impl Write for Closed {
        fn write(&mut self, _: &[u8]) -> io::Result<usize> {
            Err(io::ErrorKind::BrokenPipe.into())
        }

        fn flush(&mut self) -> io::Result<()> {
            Ok(())
        }
    }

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
    fn reports_closed_output() {
        let error = run(&mut Closed).unwrap_err();
        assert_eq!(error.kind(), io::ErrorKind::BrokenPipe);
    }
}
