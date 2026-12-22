# Calendar frontend

Install Elm 0.19.1, then from this directory run:

```sh
mkdir -p dist
elm make src/Main.elm --output=dist/elm.js
cp index.html style.css dist/
```

Start the Go server from the repository root and visit http://localhost:8080. The first build requires network access to the Elm package registry. Rebuild after changing the frontend; `dist` is generated and need not be committed. Use the arrows to change months and Today to return to the current local month.