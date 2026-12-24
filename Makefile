COVERAGE ?= 90
SHELL := bash

.PHONY: check setup fmt lint test audit lock build sbom notices

check: lint test audit

setup:
	for tool in cargo-deny cargo-llvm-cov cargo-machete; do command -v $$tool > /dev/null || cargo install --locked $$tool; done

fmt:
	cargo clippy --workspace --all-targets --all-features --fix --allow-dirty --allow-staged
	cargo fmt --all

lint:
	@cargo --version | grep -qF "$$(sed -n 's/^channel = "\(.*\)"/\1/p' rust-toolchain.toml)" || { echo "cargo is not the one from rust-toolchain.toml. Put the directory of rustup first on the PATH." >&2; exit 1; }
	cargo fmt --all --check
	CARGO_BUILD_WARNINGS=deny cargo clippy --workspace --all-targets --all-features --locked
	CARGO_BUILD_WARNINGS=deny RUSTDOCFLAGS="-D warnings" cargo doc --workspace --all-features --no-deps --locked
	cargo machete

test:
	cargo llvm-cov --workspace --all-features --locked --fail-under-lines $(COVERAGE) $(if $(UNCOVERED),--ignore-filename-regex '$(UNCOVERED)')
	cargo test --workspace --all-features --doc --locked

audit: notices
	cargo deny check

lock:
	cargo update --workspace

build:
	cargo build --workspace --release --locked

notices:
	set -o pipefail; .github/shipped.sh | .github/notices.sh NOTICES

sbom:
	command -v cargo-cyclonedx > /dev/null || cargo install --locked cargo-cyclonedx
	mkdir -p dist
	cargo cyclonedx --format json --spec-version 1.5
	find . -name template-rust.cdx.json -not -path './dist/*' -not -path './target/*' -exec mv {} dist/ \;
	find . -name '*.cdx.json' -not -path './dist/*' -not -path './target/*' -delete
	test -f dist/template-rust.cdx.json

-include project.mk
