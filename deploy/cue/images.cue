package main

// Pinned images, one per entry with a blank line in between so renovate bumps of
// neighbouring entries merge cleanly. Kept up to date by the regex manager in
// renovate.json; images with real build steps stay as Containerfiles instead
_image: {
	"actual": "docker.io/actualbudget/actual-server:26.12.0-alpine@sha256:a846c0e2696fb80ef7778def4997bdc906a85356148d4a38f62293b16d01b8bd"

	"audiobookshelf": "ghcr.io/advplyr/audiobookshelf:2.39.0@sha256:2a75a62a6f03133ec03a9464f925269fb97c9ccc2d044a469641d79297cf10ed"

	"balancia": "ghcr.io/sebitr/balancia:3.2.1@sha256:605191ddf0749dd42f001ad6a275aa5ef9b7c238c9d05ac655fdcb269289e766"

	"balancia-postgres": "docker.io/postgres:18-alpine@sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5"

	"bazarr": "ghcr.io/linuxserver/bazarr:latest@sha256:80949d78aac6b9b1fb7a242b480e74b0370a80be966fc14bdd2133ecd93098fa"

	"beszel": "docker.io/henrygd/beszel:0.21.2@sha256:b0be90bd4aee2993fde763032a5098ce4386fba43cfe5031ec017b8d9e8c97a2"

	"beszel-agent": "docker.io/henrygd/beszel-agent:0.21.2@sha256:343254226ae57a5cc6f8c23c755b1464730aba2abc7043116a2e222711ec6e1a"

	"calibre": "ghcr.io/linuxserver/calibre:9.21.0@sha256:b5fe87a9d43d88f309972ab1a45a963883405ab35913d1d80854aeeb210e41a6"

	"calibre-dl": "ghcr.io/calibrain/calibre-web-automated-book-downloader:v1.9.1@sha256:6dfa08d02fa72876f3420d39ab482dbe9613a09998d00048dd9ae26b5a297267"

	"dashy": "ghcr.io/lissy93/dashy:4.10.11@sha256:8bfd927dde60b0dedf3d5184bfd34ec821e19857aaa05e7c2b0832a251328ae2"

	"filebrowser": "ghcr.io/gtsteffaniak/filebrowser:2.2.2-beta@sha256:8017c98266858857ca73cf3d5bb364eb0e2d84cbff7d6e3b3140de5423674148"

	"flaresolverr": "ghcr.io/flaresolverr/flaresolverr:latest@sha256:c80ae007ce2ccdcd217a12426e4f039ef763ff90738c808d38810c3e59323767"

	"immich-machine-learning": "ghcr.io/immich-app/immich-machine-learning:v3.4.3@sha256:a8a8c972335745250e80b45d4bbaa5f011c3d66f17729f4ecb0ce9147d07525d"

	"immich-postgres": "ghcr.io/immich-app/postgres:18-vectorchord1.1.1@sha256:4925961ecf803aac98291f48ce127bbfd9710fbaaedf8520be8edbc14cdefc1d"

	"immich-redis": "docker.io/redis:8-alpine@sha256:7c001f908c1ff6b7cb87fabf75dce17abea4de0f4a4a1e26d94a43a7c2a4ddb2"

	"immich-server": "ghcr.io/immich-app/immich-server:v3.4.3@sha256:28d427a66d98fd2812211fb596639eab213d3450472b458601cf8de8d2e81440"

	"jdownloader": "docker.io/jlesage/jdownloader-2:v26.12.2@sha256:77052c3f0523ca7f2401ba63761cb7cc12f4a9816a75af543f0f967af36523d2"

	"jellyfin": "ghcr.io/jellyfin/jellyfin:10.11.11@sha256:45f648c382a0c8b552582fcea40e95cb17c5d475473a891cba0eb7523fb92112"

	"kavita": "ghcr.io/linuxserver/kavita:0.9.2@sha256:c2850420c2a3ae627ba50f69cc44ba83838bce687f65c882497aba54f460bbc6"

	"knightloader": "ghcr.io/junkerderprovinz/knightloader:3.2.5@sha256:242dabc07c98833be9cceafbda03b232f628f55b4a254e6232610a7131ac988a"

	"koreader": "ghcr.io/zephyros-dev/koreader:v2026.07.1@sha256:c4e48a27b6a451ce729baabb85092a202e67c92962b1eaa60f424141d89ce6f8"

	"librespeed": "ghcr.io/linuxserver/librespeed:latest@sha256:52473e2e0aa24a84391d66b0f1aeb591864af7de9cb4aaa229773aba351b94ed"

	"lidarr": "ghcr.io/linuxserver/lidarr:latest@sha256:a41dc107e2ef71a8f6dd4dffb0e3d996dbdf1861203198f59b8a522953d1e77d"

	"miniflux": "ghcr.io/miniflux/miniflux:2.3.7-distroless@sha256:0e0f97ba1f908b026a53a79813971d87e449992b115a375a41e8006b043fc6ed"

	"miniflux-postgres": "docker.io/postgres:18-alpine@sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5"

	"mood-analyzer": "ghcr.io/rflundgren/navidrome-mood-plugin:v0.10.1@sha256:fce6a9b890aec30adaa86e3c7dfa246ced58cef711f590a6c636ea88b14db118"

	"musicgrabber": "docker.io/g33kphr33k/musicgrabber:dev@sha256:9ceac38d781ef7a0bf4bb2d7dd75ddbb9a1ade16d9567e3cec2933f8405edad9"

	"navidrome": "ghcr.io/navidrome/navidrome:0.66.0@sha256:3df0fca81d2b81d3ccff31ab654dff091f87925aaf88ff1724fc4a6baed2e04f"

	"nextcloud": "docker.io/nextcloud:35.0.4@sha256:8c1f902eaa3790823facb734357a6697d606ef483a19a9db2b4999635085cfe1"

	"nextcloud-office": "docker.io/collabora/code:26.04.7.1.1@sha256:4bd55e0ce1d019bd491c661136c69eac51d8e2d0b273ce3d3da33f54f2fc798d"

	"nextcloud-postgres": "docker.io/postgres:18-alpine@sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5"

	"nextcloud-redis": "docker.io/redis:8-alpine@sha256:7c001f908c1ff6b7cb87fabf75dce17abea4de0f4a4a1e26d94a43a7c2a4ddb2"

	"paperless-gotenberg": "docker.io/gotenberg/gotenberg:9.18@sha256:6073304b61e6d264ba82e7f4efb0f419f866a15c6986662a0bc6606dd807ac78"

	"paperless-postgres": "docker.io/postgres:18-alpine@sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5"

	"paperless-redis": "docker.io/redis:8-alpine@sha256:7c001f908c1ff6b7cb87fabf75dce17abea4de0f4a4a1e26d94a43a7c2a4ddb2"

	"paperless-tika": "docker.io/apache/tika:3.4.0.0@sha256:9f3e5bb9da4229a971a4839416b3204499f20668ee834fa741a6a7504bbea7bf"

	"prowlarr": "ghcr.io/linuxserver/prowlarr:latest@sha256:e89b1e7cabe90c1764742170febaaf01bb8feb2e59c1bbcdb76a3db20fd33c3f"

	"pymedusa": "docker.io/pymedusa/medusa:master@sha256:4137a011167feb123703098769aa05fe39aedeab44c72ca261d0d5f4a3d8ba8b"

	"radarr": "ghcr.io/linuxserver/radarr:latest@sha256:19c62708aa10459ab1a71261e0b3d4827f619a08a6b0d9b10deea854b587f25a"

	"samba": "ghcr.io/servercontainers/samba:smbd-only-latest@sha256:7cd928672b082107f7a7269c25ddb9db60b64abfef692adcea849e3b4b874411"

	"scrutiny": "ghcr.io/analogj/scrutiny:v0.11.0-omnibus@sha256:076dcf959cc4565ad5d401d75132ea019a42a7e539ec95a6d6b68f88e7f82b5e"

	"slskd": "docker.io/slskd/slskd:0.26.2@sha256:d0963a3e5b16facd295bf4f2156dad0182f246b1b21a032cae12f5494c694843"

	"speedtest": "lscr.io/linuxserver/speedtest-tracker:1.17.0@sha256:3f3a5ad975afdc6eb9f85f2b8837b6fc8a785fddb4588f61021e63f12c298037"

	"syncthing": "docker.io/syncthing/syncthing:2.2.0@sha256:49a99e4b6c1304ecd7b726a0fc04c6481a51aa47b5b1cecfb7b595f2ef4f9078"

	"timetagger": "ghcr.io/almarklein/timetagger:v26.1.3-nonroot@sha256:18a81afcb249142426fcff47bf9b54c343ca718a916f03d9722b84f8d7fafac6"

	"transmission": "ghcr.io/linuxserver/transmission:latest@sha256:4b6f09cc5c6664182f957b8fa2096e80e56f53cc9fde2da6ea2ea10a848fd582"

	"trilium": "ghcr.io/triliumnext/trilium:v0.109.0@sha256:c7552787839c7a4971d11680f414934115b352275dc4731822502fb88e0bdcbd"

	"wealthfolio": "ghcr.io/wealthfolio/wealthfolio:3.14.1@sha256:083fc9542e855fa9f9ef67e3c67ab330bdea4ef8ff17e59f43ec722bff9c2530"

	"wol": "ghcr.io/sameerdhoot/wolweb:latest@sha256:5cd2aa228bc68d9e52e71c92c2aa354cab15731838e3fee80796c5209b3783f7"
}
