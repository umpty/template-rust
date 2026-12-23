COVERAGE ?= 90

.PHONY: check setup fmt lint test audit lock build

check: lint test audit

setup:
	for tool in cargo-deny cargo-llvm-cov cargo-machete; do command -v $$tool > /dev/null || cargo install --locked $$tool; done

fmt:
	cargo fmt --all

lint:
	cargo fmt --all --check
	CARGO_BUILD_WARNINGS=deny cargo clippy --workspace --all-targets --all-features --locked
	CARGO_BUILD_WARNINGS=deny RUSTDOCFLAGS="-D warnings" cargo doc --workspace --all-features --no-deps --locked
	cargo machete

test:
	cargo llvm-cov --workspace --all-features --locked --fail-under-lines $(COVERAGE)
	cargo test --workspace --all-features --doc --locked

audit:
	cargo deny check

lock:
	cargo update --workspace

build:
	cargo build --workspace --release --locked

-include project.mk
