.PHONY: check fmt lint test audit

check: lint test audit

fmt:
	cargo fmt --all

lint:
	cargo fmt --all --check
	cargo clippy --workspace --all-targets --all-features --locked -- -D warnings
	RUSTDOCFLAGS="-D warnings" cargo doc --workspace --no-deps --locked

test:
	cargo llvm-cov --workspace --all-features --locked --fail-under-lines 90

audit:
	cargo deny check
