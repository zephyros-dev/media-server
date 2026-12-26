package main

// Pinned images, one per entry with a blank line in between so renovate bumps of
// neighbouring entries merge cleanly. Kept up to date by the regex manager in
// renovate.json; images with real build steps stay as Containerfiles instead
_image: {
	"actual": "docker.io/actualbudget/actual-server:26.12.0-alpine@sha256:a846c0e2696fb80ef7778def4997bdc906a85356148d4a38f62293b16d01b8bd"

	"audiobookshelf": "ghcr.io/advplyr/audiobookshelf:2.39.0@sha256:2a75a62a6f03133ec03a9464f925269fb97c9ccc2d044a469641d79297cf10ed"

	"balancia": "ghcr.io/sebitr/balancia:3.1.3@sha256:99ed31fc723c16f209de836c74ccaa18c443a2befc2b11f7d59586b6cf1ba21d"

	"balancia-postgres": "docker.io/postgres:18-alpine@sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5"

	"bazarr": "ghcr.io/linuxserver/bazarr:latest@sha256:80949d78aac6b9b1fb7a242b480e74b0370a80be966fc14bdd2133ecd93098fa"

	"beszel": "docker.io/henrygd/beszel:0.21.2@sha256:b0be90bd4aee2993fde763032a5098ce4386fba43cfe5031ec017b8d9e8c97a2"

	"beszel-agent": "docker.io/henrygd/beszel-agent:0.21.2@sha256:343254226ae57a5cc6f8c23c755b1464730aba2abc7043116a2e222711ec6e1a"

	"calibre": "ghcr.io/linuxserver/calibre:9.18.0@sha256:dbaefbf648b2197bd25d783830b6fbe1be0da8a0cb5d837ddc9973ebc6e6e3d2"

	"calibre-dl": "ghcr.io/calibrain/calibre-web-automated-book-downloader:v1.7.2@sha256:c7d2e085e1828334653bee22fbcb2a8728bb2e2503a5c7d72601966c79510629"

	"dashy": "ghcr.io/lissy93/dashy:4.9.18@sha256:4549ee87a34db28693062184589ca5e82277bed9025b3a0b542003608361023c"

	"filebrowser": "ghcr.io/gtsteffaniak/filebrowser:2.1.5-beta@sha256:ad68b009f69e66d65a66d5f83f67b9bb5cae588614ac415dc0b23132b939f177"

	"flaresolverr": "ghcr.io/flaresolverr/flaresolverr:latest@sha256:c80ae007ce2ccdcd217a12426e4f039ef763ff90738c808d38810c3e59323767"

	"immich-machine-learning": "ghcr.io/immich-app/immich-machine-learning:v3.4.3@sha256:a8a8c972335745250e80b45d4bbaa5f011c3d66f17729f4ecb0ce9147d07525d"

	"immich-postgres": "ghcr.io/immich-app/postgres:18-vectorchord1.1.1@sha256:4925961ecf803aac98291f48ce127bbfd9710fbaaedf8520be8edbc14cdefc1d"

	"immich-redis": "docker.io/redis:8-alpine@sha256:7c001f908c1ff6b7cb87fabf75dce17abea4de0f4a4a1e26d94a43a7c2a4ddb2"

	"immich-server": "ghcr.io/immich-app/immich-server:v3.4.3@sha256:28d427a66d98fd2812211fb596639eab213d3450472b458601cf8de8d2e81440"

	"jdownloader": "docker.io/jlesage/jdownloader-2:v26.12.2@sha256:77052c3f0523ca7f2401ba63761cb7cc12f4a9816a75af543f0f967af36523d2"

	"jellyfin": "ghcr.io/jellyfin/jellyfin:10.11.11@sha256:45f648c382a0c8b552582fcea40e95cb17c5d475473a891cba0eb7523fb92112"

	"kavita": "ghcr.io/linuxserver/kavita:0.9.2@sha256:c2850420c2a3ae627ba50f69cc44ba83838bce687f65c882497aba54f460bbc6"

	"knightloader": "ghcr.io/junkerderprovinz/knightloader:3.0.5@sha256:47db941896a228699cd8ef77f91a37a66784ff00d33f92ed8e03841da10dc5ba"

	"koreader": "ghcr.io/zephyros-dev/koreader:v2026.07.1@sha256:c4e48a27b6a451ce729baabb85092a202e67c92962b1eaa60f424141d89ce6f8"

	"librespeed": "ghcr.io/linuxserver/librespeed:latest@sha256:1091b6a15fe7972bbd83ceee2dcc989e5111243226cb3c8cc606a796ca058080"

	"lidarr": "ghcr.io/linuxserver/lidarr:latest@sha256:a41dc107e2ef71a8f6dd4dffb0e3d996dbdf1861203198f59b8a522953d1e77d"

	"miniflux": "ghcr.io/miniflux/miniflux:2.3.7-distroless@sha256:0e0f97ba1f908b026a53a79813971d87e449992b115a375a41e8006b043fc6ed"

	"miniflux-postgres": "docker.io/postgres:18-alpine@sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5"

	"mood-analyzer": "ghcr.io/rflundgren/navidrome-mood-plugin:v0.10.1@sha256:fce6a9b890aec30adaa86e3c7dfa246ced58cef711f590a6c636ea88b14db118"

	"musicgrabber": "docker.io/g33kphr33k/musicgrabber:dev@sha256:e20e0ffa790c09efca34efd4eb8f2604140a815fd2a5b9acb3436989ec8a773c"

	"navidrome": "ghcr.io/navidrome/navidrome:0.64.2@sha256:38dc2727bfcfd5ede290f8ada114fc90368146f265ae4701ddddbcbe2a44ee52"

	"nextcloud": "docker.io/nextcloud:35.0.4@sha256:8c1f902eaa3790823facb734357a6697d606ef483a19a9db2b4999635085cfe1"

	"nextcloud-office": "docker.io/collabora/code:26.04.7.1.1@sha256:4bd55e0ce1d019bd491c661136c69eac51d8e2d0b273ce3d3da33f54f2fc798d"

	"nextcloud-postgres": "docker.io/postgres:18-alpine@sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5"

	"nextcloud-redis": "docker.io/redis:8-alpine@sha256:7c001f908c1ff6b7cb87fabf75dce17abea4de0f4a4a1e26d94a43a7c2a4ddb2"

	"paperless-gotenberg": "docker.io/gotenberg/gotenberg:9.16@sha256:bb1516dc41ef6cfdea4a38101db56613d21238c6e7bd4cc0066c054a83634c1d"

	"paperless-postgres": "docker.io/postgres:18-alpine@sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5"

	"paperless-redis": "docker.io/redis:8-alpine@sha256:7c001f908c1ff6b7cb87fabf75dce17abea4de0f4a4a1e26d94a43a7c2a4ddb2"

	"paperless-tika": "docker.io/apache/tika:3.4.0.0@sha256:9f3e5bb9da4229a971a4839416b3204499f20668ee834fa741a6a7504bbea7bf"

	"prowlarr": "ghcr.io/linuxserver/prowlarr:latest@sha256:e89b1e7cabe90c1764742170febaaf01bb8feb2e59c1bbcdb76a3db20fd33c3f"

	"pymedusa": "docker.io/pymedusa/medusa:master@sha256:4137a011167feb123703098769aa05fe39aedeab44c72ca261d0d5f4a3d8ba8b"

	"radarr": "ghcr.io/linuxserver/radarr:latest@sha256:70ac2568d013c5dbdd19c4d44096aa21bf6bd4f72df1c0acbb5a032074b3ca3d"

	"samba": "ghcr.io/servercontainers/samba:smbd-only-latest@sha256:7cd928672b082107f7a7269c25ddb9db60b64abfef692adcea849e3b4b874411"

	"scrutiny": "ghcr.io/analogj/scrutiny:v0.11.0-omnibus@sha256:076dcf959cc4565ad5d401d75132ea019a42a7e539ec95a6d6b68f88e7f82b5e"

	"slskd": "docker.io/slskd/slskd:0.26.2@sha256:d0963a3e5b16facd295bf4f2156dad0182f246b1b21a032cae12f5494c694843"

	"speedtest": "lscr.io/linuxserver/speedtest-tracker:1.15.3@sha256:60bc15f1b022a47571999bc139d0bf2c842ea98b60f227f274ba3cc6c21adc23"

	"syncthing": "docker.io/syncthing/syncthing:2.2.0@sha256:49a99e4b6c1304ecd7b726a0fc04c6481a51aa47b5b1cecfb7b595f2ef4f9078"

	"timetagger": "ghcr.io/almarklein/timetagger:v26.1.3-nonroot@sha256:18a81afcb249142426fcff47bf9b54c343ca718a916f03d9722b84f8d7fafac6"

	"transmission": "ghcr.io/linuxserver/transmission:latest@sha256:4b6f09cc5c6664182f957b8fa2096e80e56f53cc9fde2da6ea2ea10a848fd582"

	"trilium": "ghcr.io/triliumnext/trilium:v0.108.1@sha256:a023f1a6ffec527b0c4bff509f2f9a910aabeed7ec9be7858067646b99487bce"

	"wealthfolio": "ghcr.io/wealthfolio/wealthfolio:3.13.1@sha256:a51bf08440ec3c517b728e4d5a7d9134cc564e1749eec45bd4f0b7f39573336e"

	"wol": "ghcr.io/sameerdhoot/wolweb:latest@sha256:5cd2aa228bc68d9e52e71c92c2aa354cab15731838e3fee80796c5209b3783f7"
}
