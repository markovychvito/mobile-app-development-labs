# Багатоетапне збирання: у фінальному образі лише скомпільований
# бінарник і мінімальний runtime, без Dart SDK (~10 МБ замість ~800).
# Образ dart:stable мультиархітектурний, тож на Raspberry Pi (arm64)
# він збирається так само, як на ноутбуці (amd64).
FROM dart:stable AS build
WORKDIR /app
COPY pubspec.* ./
RUN dart pub get
COPY . .
RUN dart pub get --offline && dart compile exe bin/server.dart -o /app/server

FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /app/server /app/server
ENV DATA_FILE=/data/db.json
EXPOSE 8080
CMD ["/app/server"]
