FROM golang:1.27rc2-trixie AS addchain
RUN go install github.com/mmcloughlin/addchain/cmd/addchain@v0.4.0

FROM debian:13 AS fiat-crypto
RUN apt-get update && apt-get install -y git build-essential ca-certificates coq ocaml-findlib libcoq-ocaml-dev jq
WORKDIR /fiat-crypto
RUN git clone --depth 1 --branch v0.1.6 --recursive https://github.com/mit-plv/fiat-crypto .
RUN eval $(opam env) && make -j4 standalone-ocaml SKIP_BEDROCK2=1
# Copy all /fiat-crypto/src/ExtractionOCaml/* executables to /usr/local/bin/
WORKDIR /fiat-crypto-tools
RUN find /fiat-crypto/src/ExtractionOCaml -type f -executable -exec cp {} /fiat-crypto-tools/ \;

FROM gcr.io/distroless/base-debian13:latest
COPY --from=fiat-crypto /fiat-crypto-tools/fiat_crypto /usr/local/bin/
COPY --from=addchain /go/bin/addchain /usr/local/bin/
