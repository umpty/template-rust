.PHONY: check setup fmt lint test audit lock

check: lint test audit

setup:
	for tool in cargo-deny cargo-llvm-cov cargo-machete; do command -v $$tool > /dev/null || cargo install --locked $$tool; done

fmt:
	cargo fmt --all

lint:
	cargo fmt --all --check
	cargo clippy --workspace --all-targets --all-features --locked -- -D warnings
	RUSTDOCFLAGS="-D warnings" cargo doc --workspace --no-deps --locked
	cargo machete

test:
	cargo llvm-cov --workspace --all-features --locked --fail-under-lines 90
	cargo test --workspace --doc --locked

audit:
	cargo deny check

lock:
	cargo generate-lockfile
