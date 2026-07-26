FROM cirrusci/flutter:3.22 AS builder

WORKDIR /app

COPY . .

RUN flutter pub get
RUN flutter build apk --release

FROM alpine:3.20 AS runner

COPY --from=builder /app/build/app/outputs/flutter-apk/app-release.apk /app-release.apk
