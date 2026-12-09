package main

// Pinned images, one per entry with a blank line in between so renovate bumps of
// neighbouring entries merge cleanly. Kept up to date by the regex manager in
// renovate.json; images with real build steps stay as Containerfiles instead
_image: {
	"actual": "docker.io/actualbudget/actual-server:26.11.0-alpine@sha256:01ac24a51c6f585aba287c1bf1e96fcda46ab16a05952817c637415213251aa3"

	"audiobookshelf": "ghcr.io/advplyr/audiobookshelf:2.37.2@sha256:b897c33f05972fb1bf484f7487bc878fa91ec8691335c1db6e2929c3a7658efa"

	"balancia": "docker.io/sebitro/balancia:0.1.0@sha256:65f60255a7faf31a7c2689c5c8f68e2dc28aaf7f52bbd1f8f4f96f78d87705a0"

	"balancia-postgres": "docker.io/postgres:18-alpine@sha256:de302739e59901d9727de2cad329b2ea78f8ea48f8c01e77b0c96f5599c09a16"

	"bazarr": "ghcr.io/linuxserver/bazarr:latest@sha256:77e30b8d0b2c2c5e23b011bb14b37ca590f17627bf2f0b4852323a3e6acd3ec6"

	"beszel": "docker.io/henrygd/beszel:0.21.2@sha256:b0be90bd4aee2993fde763032a5098ce4386fba43cfe5031ec017b8d9e8c97a2"

	"beszel-agent": "docker.io/henrygd/beszel-agent:0.21.2@sha256:343254226ae57a5cc6f8c23c755b1464730aba2abc7043116a2e222711ec6e1a"

	"calibre": "ghcr.io/linuxserver/calibre:9.18.0@sha256:dbaefbf648b2197bd25d783830b6fbe1be0da8a0cb5d837ddc9973ebc6e6e3d2"

	"calibre-dl": "ghcr.io/calibrain/calibre-web-automated-book-downloader:v1.7.2@sha256:c7d2e085e1828334653bee22fbcb2a8728bb2e2503a5c7d72601966c79510629"

	"dashy": "ghcr.io/lissy93/dashy:4.9.18@sha256:4549ee87a34db28693062184589ca5e82277bed9025b3a0b542003608361023c"

	"filebrowser": "ghcr.io/gtsteffaniak/filebrowser:2.1.5-beta@sha256:ad68b009f69e66d65a66d5f83f67b9bb5cae588614ac415dc0b23132b939f177"

	"flaresolverr": "ghcr.io/flaresolverr/flaresolverr:latest@sha256:c80ae007ce2ccdcd217a12426e4f039ef763ff90738c808d38810c3e59323767"

	"immich-machine-learning": "ghcr.io/immich-app/immich-machine-learning:v3.4.2@sha256:739405742a79bd7447227c553bb62ed5491aa36acf00bc667af7f9c93b6fae91"

	"immich-postgres": "ghcr.io/immich-app/postgres:18-vectorchord1.1.1@sha256:4925961ecf803aac98291f48ce127bbfd9710fbaaedf8520be8edbc14cdefc1d"

	"immich-redis": "docker.io/redis:8-alpine@sha256:87c61606a75b9881ae72965b6c1e3a6d676294877cad108035812c34b06b7434"

	"immich-server": "ghcr.io/immich-app/immich-server:v3.4.2@sha256:fc880c1bf665b4aab1e74c15e56ab871225989cd546536e6b77e771869af06bd"

	"jdownloader": "docker.io/jlesage/jdownloader-2:v26.09.1@sha256:bd6cd2fdc72818f30207e677b33cd7f1b425048c4e7132624e541e99f992be4c"

	"jellyfin": "ghcr.io/jellyfin/jellyfin:10.11.11@sha256:45f648c382a0c8b552582fcea40e95cb17c5d475473a891cba0eb7523fb92112"

	"kavita": "ghcr.io/linuxserver/kavita:0.9.1@sha256:a8278b5343067887ecb83b80dcaf8eef52106c8d6a18c51f2a94f8d1f9032d2e"

	"knightloader": "ghcr.io/junkerderprovinz/knightloader:3.0.5@sha256:47db941896a228699cd8ef77f91a37a66784ff00d33f92ed8e03841da10dc5ba"

	"koreader": "ghcr.io/zephyros-dev/koreader:v2026.07.1@sha256:c4e48a27b6a451ce729baabb85092a202e67c92962b1eaa60f424141d89ce6f8"

	"librespeed": "ghcr.io/linuxserver/librespeed:latest@sha256:6785d114df3659c5ed4b8f6d4ad8d9e62652d09805a6d2b369196480b0489c9b"

	"lidarr": "ghcr.io/linuxserver/lidarr:latest@sha256:3f8b3852b29be71c5cc3d070350d9993931323c96d0fadfbc64235794b3fc1af"

	"miniflux": "ghcr.io/miniflux/miniflux:2.3.6-distroless@sha256:97d6c1b53be499b90293f4e0f1e1506ff2bce934fba959ace8df8569c061e087"

	"miniflux-postgres": "docker.io/postgres:18-alpine@sha256:de302739e59901d9727de2cad329b2ea78f8ea48f8c01e77b0c96f5599c09a16"

	"mood-analyzer": "ghcr.io/rflundgren/navidrome-mood-plugin:v0.10.1@sha256:fce6a9b890aec30adaa86e3c7dfa246ced58cef711f590a6c636ea88b14db118"

	"musicgrabber": "docker.io/g33kphr33k/musicgrabber:dev@sha256:eaeffdb9256e8126cb8f8060d2f7c698a763d87803c20961f7c899751c4d275c"

	"navidrome": "ghcr.io/navidrome/navidrome:0.64.2@sha256:38dc2727bfcfd5ede290f8ada114fc90368146f265ae4701ddddbcbe2a44ee52"

	"nextcloud": "docker.io/nextcloud:35.0.3@sha256:8b59ac6b521409e84ae084429f1cc9e4b381aa39d836ac38f7a03e9fb913fd9f"

	"nextcloud-office": "docker.io/collabora/code:26.04.6.2.1@sha256:a2f5d4e88addd46033d8440f7a13b82f7e6fe444bf8c6b5a3eadc789f0b5342b"

	"nextcloud-postgres": "docker.io/postgres:18-alpine@sha256:de302739e59901d9727de2cad329b2ea78f8ea48f8c01e77b0c96f5599c09a16"

	"nextcloud-redis": "docker.io/redis:8-alpine@sha256:87c61606a75b9881ae72965b6c1e3a6d676294877cad108035812c34b06b7434"

	"paperless-gotenberg": "docker.io/gotenberg/gotenberg:9.5@sha256:a0f596c2aeee6391c24ccf2953737971f13976b14d4240525a447f209185e2c8"

	"paperless-postgres": "docker.io/postgres:18-alpine@sha256:de302739e59901d9727de2cad329b2ea78f8ea48f8c01e77b0c96f5599c09a16"

	"paperless-redis": "docker.io/redis:8-alpine@sha256:87c61606a75b9881ae72965b6c1e3a6d676294877cad108035812c34b06b7434"

	"paperless-tika": "docker.io/apache/tika:3.3.3.0@sha256:326b238b37904c94ff61fed87afe0af72e6a29fa715933b10af97b7d56f1d4cb"

	"prowlarr": "ghcr.io/linuxserver/prowlarr:latest@sha256:5411875d60114c4cedeb0a681b531da790b22e1901d7b15563a742dccea6e628"

	"pymedusa": "docker.io/pymedusa/medusa:master@sha256:0caf2991d15030b99864158144903c1d2b5f4f9ff019ec4450c4f1cb33569857"

	"radarr": "ghcr.io/linuxserver/radarr:latest@sha256:aadd795db4c32fd8a94afce373491d37e8030a1c876b845b5eb37f18e79b9bda"

	"samba": "ghcr.io/servercontainers/samba:smbd-only-latest@sha256:31b90ea7fe3258d30fccd971c85743b92694605f4b43dc8a4df23a202fced06a"

	"scrutiny": "ghcr.io/analogj/scrutiny:v0.10.0-omnibus@sha256:90062edac57a2bd891d641344184f5f730f19394b1124f6fc53904a3d8cb21c2"

	"slskd": "docker.io/slskd/slskd:0.26.2@sha256:d0963a3e5b16facd295bf4f2156dad0182f246b1b21a032cae12f5494c694843"

	"speedtest": "lscr.io/linuxserver/speedtest-tracker:1.15.1@sha256:132d35a355474be17822e2ff3df4866407187ca978a768935fea06f52ae24493"

	"syncthing": "docker.io/syncthing/syncthing:2.1.7@sha256:2b71da7c0d0a91a6ae5285ad079226fecc0a365d08b27720e1f7037b018f7546"

	"timetagger": "ghcr.io/almarklein/timetagger:v26.1.3-nonroot@sha256:18a81afcb249142426fcff47bf9b54c343ca718a916f03d9722b84f8d7fafac6"

	"transmission": "ghcr.io/linuxserver/transmission:latest@sha256:dcb8d17da64dbcdcb3662a3dbaa491d864d0f3eb6f8c0701244a25a61abf0da9"

	"trilium": "ghcr.io/triliumnext/trilium:v0.108.0@sha256:2d4031c311d6395efddd29a006f2c4fab6b785aea35773ad0357d74c5fe90c43"

	"wealthfolio": "ghcr.io/wealthfolio/wealthfolio:3.13.0@sha256:6600feaa06910a35854bc07a4cdf943a29b4a7a443190912e3d3c02288533ed2"

	"wol": "ghcr.io/sameerdhoot/wolweb:latest@sha256:5cd2aa228bc68d9e52e71c92c2aa354cab15731838e3fee80796c5209b3783f7"
}
