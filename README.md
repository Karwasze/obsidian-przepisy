# vault

A web viewer for recipes and products, written in [Blood](https://blood-lang.org). They are kept in an SQLite database. Given an Obsidian vault, it shows the other notes in it as well, with working wikilinks and images. Search ignores Polish accents. Files are read on every request, so edits to them show up on reload.

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood build -o build/vault
./build/vault                       # http://localhost:4321, with the notes in ./Obsidian if it exists
./build/vault ~/Other/Vault 8080    # another vault and port
```

`blood test` runs the tests. Blood is pre-alpha, so `package.blood` pins version 0.0.30.

The server answers only on this computer and has no login. It shows every note, including those with `dg-publish: false`.

| Variable | Meaning |
| --- | --- |
| `VAULT_DATABASE` | Path of the database, `products.db` by default |
| `VAULT_HOSTS` | Opens the viewer to the network. Lists the host names it answers to, separated by commas. IP addresses always work |

## Products and recipes

Both are in `products.db`, in the directory the program is started from, along with the pictures that recipes show. It is the only copy of changes made in the viewer, so back it up. On the first start it is filled from `Lista produktów.md` and the notes in `Przepisy/` of a vault, which is not needed after that. From then on the viewer shows the database in place of those notes, at the same addresses, so wikilinks to them keep working. Edits to the notes, and new notes in `Przepisy/`, have no effect.

To import the notes again, stop the program and delete `products.db`, and start it with the path of a vault that has them. This also deletes every change made in the viewer.

An ingredient is linked to a product, and its calories are calculated from the grams. Calories entered by hand win over that, and are marked with `*`. An ingredient that is not a product, such as a sauce from the same recipe, needs its calories entered. A product can't be deleted while a recipe uses it.

`kcal` of a product is per 100 g and is `NULL` when negligible (`pomijalny`). Any SQLite tool can open the file:

```sh
sqlite3 products.db "SELECT name, kcal FROM products WHERE kcal < 30 ORDER BY kcal"
sqlite3 products.db ".backup backup.db"
```

## Kubernetes

Pushing a tag such as `v0.1.0` builds `ghcr.io/karwasze/obsidian-przepisy` and sets the same version in the chart. GitHub makes a new package private: make it public in its settings, or set `imagePullSecrets`.

```sh
git pull
helm upgrade --install przepisy charts/przepisy -f charts/przepisy/values-microk8s.yaml   # microk8s
helm upgrade --install przepisy charts/przepisy                                           # minikube
```

On microk8s the database is `/data/config/przepisy/database/products.db` on the node, set by `persistence.hostPath`. Without that setting it is in a claim, and Helm prints the command that copies yours in. The pod waits until there is one. After that the one in the cluster is separate from your local `products.db`. It is kept when the release is uninstalled, and backed up daily to `/data/przepisy-backups` on the node.

The viewer still has no login, so anyone who can reach it can change the recipes. Names other than `przepisy` go in `allowedHosts`.

Not supported: callouts, math, `==highlights==`, and showing an embedded note in place (it becomes a link).
