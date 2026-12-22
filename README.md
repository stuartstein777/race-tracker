# Race Tracker

A starting point for tracking races and training, with a calendar frontend.

## Run locally

Install Go 1.24 or newer and Elm 0.19.1. From the repository root:

```sh
cd frontend
mkdir -p dist
elm make src/Main.elm --output=dist/elm.js
cp index.html style.css dist/
cd ..
go run .
```

Open http://localhost:8080. Use the arrows to navigate months, or Today to return to the current month. The first Elm build downloads dependencies from the Elm package registry.

The server creates `race-tracker.db` in the current directory. Set `DATABASE_PATH` to choose another SQLite file and `ADDR` to change the listening address (default `:8080`). `GET /api/health` checks the database connection.

This first step provides the calendar and backend foundation; adding races and training plans is not yet implemented.

Run backend tests with `go test ./...`.