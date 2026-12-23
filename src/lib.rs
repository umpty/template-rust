#![forbid(unsafe_code)]

use std::io::{self, Write};

pub fn greet(name: &str) -> String {
    format!("hello, {name}")
}

pub fn run(out: &mut impl Write) -> io::Result<()> {
    let _ = cpal::default_host().id();
    writeln!(out, "{}", greet("world"))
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
}
