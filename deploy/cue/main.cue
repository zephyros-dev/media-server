package main

import (
	"encoding/json"
	"encoding/yaml"
	"list"
	"path"
	"strings"
	core "cue.dev/x/k8s.io/api/core/v1"
)

// Populated at export time via: cue export . -l '"factEmbed"' json: -
// Must be a regular (non-hidden) field: CLI-injected data files only unify
// into the internal value graph for non-hidden fields, so this is filtered
// back out by deploy/tasks/common/facts.py rather than being named with a "_" prefix.
factEmbed: _
// Type check for fact
_fact: factEmbed & {
	disks: {
		storage?: {
			fs_type: *"btrfs" | string
			disks_list: [...string]
		}
		parity?: {
			fs_type: *"ext4" | string
			disks_list: [...string]
		}
	}

	//  Root volume folder
	global_volume_path: string
	// Media folder, shared among Jellyfin, Pymedusa, Radarr, bazarr for hardlink
	global_media: string
	// Global folder for manual download file
	global_download: string
}

// Pins from images.cue must carry a digest
_image: [string]: =~"@sha256:[0-9a-f]{64}$"

// Pinned images as podman kube play takes them: digest only, since it rejects
// `repo:tag@sha256:...` (the tag is only for renovate). Exported, so the deploy knows
// which image an app runs (calibre's one-off containers)
container_images: {
	for name, ref in _image {
		let _repo = strings.Split(ref, "@")[0]

		// The tag is a ':' in the last path segment; one before it is a registry port
		let _colon = strings.LastIndex(_repo, ":")
		(name): [
			if _colon > strings.LastIndex(_repo, "/") {strings.SliceRunes(_repo, 0, _colon)},
			_repo,
		][0] + "@" + strings.Split(ref, "@")[1]
	}
}

_profile: {
	lsio: {
		metadata: annotations: "io.podman.annotations.userns": "keep-id:uid=911,gid=911"
		spec: containers: [...{
			securityContext: {
				runAsUser:  0
				runAsGroup: 0
			}
		}]
	}
	rootless: spec: containers: [...{
		securityContext: {
			runAsUser:  _fact.host.uid
			runAsGroup: _fact.host.gid
		}
	}]
	userns_share: metadata: annotations: "io.podman.annotations.userns": "keep-id"
	rootless_userns: rootless & userns_share
	gpu: {
		if _fact.nvidia_installed {
			resources: limits: "nvidia.com/gpu=all": 1
			securityContext: seLinuxOptions: type:   "spc_t"
		}
		if !_fact.nvidia_installed {
			resources: limits: "podman.io/device=/dev/dri": 1
		}
	}
}

application_backup: strings.Join([for k, v in application if v.param.backup {k}], " ")

application: [applicationName=string]: {
	param: {
		become:       *false | bool
		backup:       *false | bool // Whether to backup
		caddy_proxy?: uint16 | string
		caddy_rewrite?: [...{
			src:  string
			dest: string
		}]
		staging:                       *true | bool  // Run on staging
		caddy_sso:                     *false | bool // Use basic auth for service
		dashy_icon?:                   string        // Custom dashy icon path
		dashy_show:                    *true | bool  // Show service endpoint in dashy
		dashy_name?:                   string        // Use custom name on dashy
		dashy_url_path:                *"" | string
		dashy_statusCheckAcceptCodes?: uint16 & >99 & <600
		quadlet_kube_options?: {
			[string]: string
		}
		quadlet_build_options?: {
			[string]: string
		}
		quadlet_unit_options?: {
			[string]: string
		}
		postgres_action: *"none" | "export" | "import" | "clean"
		preserve_volume: *true | bool
		state:           *"started" | "absent"
		volumes?: {
			[string]: string
		}
		secret?: {
			[string]: {
				type:    "file" | "env"
				content: string
			}
		}
	}

	transform: {
		volumes: [string]: {
			type:  "pvc" | "file" | "absolutePathDir" | "relativePathDir"
			value: string
		}
		// This is for url parsable name
		// applicationName is reserved for proper UNIX file path and cuelang key name
		applicationCanonName: strings.Replace(applicationName, "_", "-", -1)
		volumes: {
			if param.volumes != _|_
			for k, v in param.volumes {"\(k)": {
				_volume_path: path.Join([_fact.global_volume_path, applicationName, path.Clean(v)])
				if v == "pvc" {
					type:  "pvc"
					value: "\(applicationCanonName)-\(k)"
				}
				if v =~ "\/.+[^\/]$" {
					type: "file"
					if path.IsAbs(v) {
						value: path.Clean(v)
					}
					if !path.IsAbs(v) {
						value: _volume_path
					}
				}
				if v =~ ".+\/$" {
					if path.IsAbs(v) {
						type:  "absolutePathDir"
						value: path.Clean(v)
					}
					if !path.IsAbs(v) {
						type:  "relativePathDir"
						value: _volume_path
					}
				}
			}}
		}
		#caddy_proxy: {
			in:        uint16
			_host_url: "http://\(_fact.caddyfile_host_address):\(in)"
			if pod == null || param.become {
				out: _host_url
			}
			if pod != null {
				if pod.spec.hostNetwork {
					out: "http://\(_fact.caddyfile_host_address):\(in)"
				}
				if !param.become && !pod.spec.hostNetwork && param.quadlet_kube_options.Network == _|_ {
					out: "http://\(applicationCanonName):\(in)"
				}
				if param.quadlet_kube_options.Network != _|_
				if param.quadlet_kube_options.Network == "pasta" {
					out: _host_url
				}
			}
		} | {
			in:  string
			out: in
		}
		if param.caddy_proxy != _|_ {
			caddy_proxy_url: (#caddy_proxy & {in: param.caddy_proxy}).out
		}

		if _fact.host.hostname != "staging" {
			state: param.state
		}
		if _fact.host.hostname == "staging" {
			if param.staging {
				state: param.state
			}
			if !param.staging {
				state: "absent"
			}
		}
	}

	pod: *null | core.#Pod & {// The default value has to be null here since combining it with values that have the same type will cause the value to only exists with the later one
		apiVersion: "v1"
		kind:       "Pod"
		metadata: {
			annotations: "io.podman.annotations.infra.name": "\(transform.applicationCanonName)-pod"
			name: transform.applicationCanonName
		}
		spec: {
			hostNetwork: *false | bool
			volumes: list.Concat([[for k, v in transform.volumes {
				name: k
				if v.type == "pvc" {
					persistentVolumeClaim: claimName: v.value
				}
				if v.type == "file" {
					hostPath: {
						path: v.value
						type: "File"
					}
				}
				if v.type == "absolutePathDir" || v.type == "relativePathDir" {
					hostPath: {
						path: v.value
						type: "Directory"
					}
				}
			}], [
				if param.secret != _|_
				for k, v in param.secret if v.type == "file" {
					name: k
					secret: {
						secretName: transform.applicationCanonName
						items: [{
							key:  k
							path: k
						}]
					}
				}]])
		}
	}

	// Waiting for the function to check existence and concrete value
	// https://github.com/cue-lang/cue/issues/943

	#secret: [
		if param.secret != _|_ {
			core.#Secret & {
				apiVersion: "v1"
				kind:       "Secret"
				metadata: {
					name: transform.applicationCanonName
				}
				type: "Opaque"
				stringData: {
					for k, v in param.secret if v.type == "file" {
						"\(k)": v.content
					}
				} & {
					for k, v in param.secret if v.type == "env" {
						"\(k)": v.content
					}
				}
			}
		},
	]

	#volume: [
		for k, v in transform.volumes if v.type == "pvc" {
			core.#PersistentVolumeClaim & {
				apiVersion: "v1"
				kind:       "PersistentVolumeClaim"
				metadata: {
					name: "\(applicationName)-\(k)"
				}
			}
		}]

	// The pod as deployed: containers whose image is pinned in images.cue run that
	// ref directly instead of a locally built image.
	// A copy, since the image fields of pod are already concrete
	_pod_manifest: _
	if pod != null {
		_pod_manifest: {
			for k, v in pod if k != "spec" {(k): v}
			spec: {
				for k, v in pod.spec if k != "containers" {(k): v}
				containers: [for c in pod.spec.containers {
					for k, v in c if k != "image" {(k): v}
					if container_images[c.image] != _|_ {
						image: container_images[c.image]
					}
					if container_images[c.image] == _|_ {
						image: c.image
					}
				}]
			}
		}
	}

	// Have to use MarshalStream since cue export does not make stream yaml
	manifest: yaml.MarshalStream(list.Concat([[
		if pod == null {null},
		if pod != null {_pod_manifest},
	], #secret, #volume]))
}

application: {
	actual: {
		param: {
			backup:      true
			dashy_icon:  "hl-actual-budget"
			caddy_proxy: 5006
			volumes: {
				data: "./data/"
			}
		}
		pod: _profile.userns_share & {
			spec: containers: [{
				name:  "web"
				image: "actual"
				volumeMounts: [{
					name:      "data"
					mountPath: "/data:z"
				}]
			}]
		}
	}
	audiobookshelf: {
		param: {
			backup:      true
			caddy_proxy: 80
			volumes: {
				audiobooks: "\(_fact.global_storage)/Audiobooks/"
				config:     "./config/"
				metadata:   "./metadata/"
				podcasts:   "\(_fact.global_storage)/Podcasts/"
			}
		}
		pod: _profile.rootless_userns & {
			spec: containers: [{
				name:  "web"
				image: "audiobookshelf"
				securityContext: capabilities: add: ["CAP_NET_BIND_SERVICE"]
				volumeMounts: [{
					name:      "audiobooks"
					mountPath: "/audiobooks"
				}, {
					name:      "config"
					mountPath: "/config:z"
				}, {
					name:      "metadata"
					mountPath: "/metadata:z"
				}, {
					name:      "podcasts"
					mountPath: "/podcasts"
				}]
			}]
		}
	}

	// https://github.com/sebitr/balancia
	// Expense splitter. The app runs its own background jobs and migrations; the database is
	// reached over the pod's localhost, so DATABASE_URL is set instead of the image's "db" host
	balancia: {
		param: {
			backup:      true
			caddy_proxy: 3000
			dashy_icon:  "/icons/icon-192.png"
			volumes: {
				database: "./database/"
				uploads:  "./uploads/"
			}
			secret: {
				balancia_postgres_password: {
					type:    "env"
					content: _fact.balancia_postgres_password
				}
				balancia_auth_secret: {
					type:    "env"
					content: _fact.balancia_auth_secret
				}
				balancia_database_url: {
					type:    "env"
					content: "postgres://balancia:\(_fact.balancia_postgres_password)@localhost:5432/balancia"
				}
			}
		}
		pod: _profile.rootless_userns & {
			spec: containers: list.Concat([[{
				name:  "postgres"
				image: "balancia-postgres"
				env: [{
					name:  "POSTGRES_USER"
					value: "balancia"
				}, {
					name:  "POSTGRES_DB"
					value: "balancia"
				}, {
					// Deterministic collation, as upstream's compose file does
					name:  "POSTGRES_INITDB_ARGS"
					value: "--locale=C --encoding=UTF8"
				}, {
					name: "POSTGRES_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "balancia"
						key:  "balancia_postgres_password"
					}
				}]
				volumeMounts: [{
					name:      "database"
					mountPath: "/var/lib/postgresql:z"
				}]
			}], [if param.postgres_action == "none" for v in [{
				name:  "web"
				image: "balancia"
				env: [{
					name:  "APP_URL"
					value: "https://balancia.\(_fact.server_domain)"
				}, {
					// Only caddy sits in front of it
					name:  "TRUSTED_PROXY_HOPS"
					value: "1"
				}, {
					name:  "STORAGE_LOCAL_PATH"
					value: "/data/uploads"
				}, {
					// Nothing leaves the instance, not even crash reports
					name:  "TELEMETRY_MODE"
					value: "off"
				}, {
					name: "POSTGRES_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "balancia"
						key:  "balancia_postgres_password"
					}
				}, {
					name: "DATABASE_URL"
					valueFrom: secretKeyRef: {
						name: "balancia"
						key:  "balancia_database_url"
					}
				}, {
					name: "AUTH_SECRET"
					valueFrom: secretKeyRef: {
						name: "balancia"
						key:  "balancia_auth_secret"
					}
				}]
				volumeMounts: [{
					name:      "uploads"
					mountPath: "/data/uploads:z"
				}]
			}] {v}]])
		}
	}

	bazarr: {
		param: {
			backup:                       true
			caddy_proxy:                  6767
			dashy_statusCheckAcceptCodes: 401
			volumes: {
				config: "./web/config/"
				home:   "\(_fact.global_media)/"
			}
		}
		pod: _profile.lsio & {
			spec: containers: [{
				name:  "web"
				image: "bazarr"
				volumeMounts: [{
					name:      "config"
					mountPath: "/config:z"
				}, {
					name:      "home"
					mountPath: "/home"
				}]
			}]
		}
	}

	// https://beszel.dev/ - host and container monitoring (hub + agent)
	beszel: {
		param: {
			backup:      true
			caddy_proxy: 8090
			volumes: {
				data:  "./data/"
				agent: "./agent/"
				// Folder, not the socket itself: a socket can't be a hostPath of type File
				podman: "/run/user/\(_fact.host.uid)/podman/"
				media:  "\(_fact.global_media)/"
			}
			secret: {
				user_password: {
					type:    "env"
					content: _fact.beszel_user_password
				}
				// Enabled on the hub as a permanent universal token by service/beszel.yaml
				agent_token: {
					type:    "env"
					content: _fact.beszel_agent_token
				}
			}
		}
		// Host network, so the agent sees the host's real interfaces. The hub listens on
		// 8090, which caddy reaches through the host and the firewall keeps off the LAN.
		// Container root is the host user in rootless podman, so the agent can use the
		// user's podman socket
		pod: spec: {
			hostNetwork: true
			containers: list.Concat([[{
				name:  "hub"
				image: "beszel"
				env: [{
					name:  "APP_URL"
					value: "https://beszel.\(_fact.server_domain)"
				}, {
					// First user, created on first start
					name:  "USER_EMAIL"
					value: "admin@\(_fact.server_domain)"
				}, {
					name: "USER_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "beszel"
						key:  "user_password"
					}
				}]
				volumeMounts: [{
					name:      "data"
					mountPath: "/beszel_data:Z"
				}]
			}], [
				{
					name:  "agent"
					image: "beszel-agent"
					// SELinux otherwise blocks the podman socket despite file permissions
					securityContext: seLinuxOptions: type: "container_runtime_t"
					env: [{
						name:  "HUB_URL"
						value: "http://localhost:8090"
					}, {
						// The hub's public key, only known once it has started, so
						// service/beszel.yaml fetches it into this file. Until then the
						// agent exits and is restarted
						name:  "KEY_FILE"
						value: "/var/lib/beszel-agent/hub_key"
					}, {
						name: "TOKEN"
						valueFrom: secretKeyRef: {
							name: "beszel"
							key:  "agent_token"
						}
					}, {
						// WebSocket to the hub only, no SSH listener on the host
						name:  "DISABLE_SSH"
						value: "true"
					}, {
						name:  "DOCKER_HOST"
						value: "unix:///run/podman-host/podman.sock"
					}]
					volumeMounts: [{
						name:      "agent"
						mountPath: "/var/lib/beszel-agent:Z"
					}, {
						// No relabel: the socket stays the host's (see securityContext)
						name:      "podman"
						mountPath: "/run/podman-host"
					}, {
						// Picked up as an extra disk by its /extra-filesystems/ path
						name:      "media"
						mountPath: "/extra-filesystems/media:ro"
					}]
				},
			]])
		}
	}

	caddy: {
		param: {
			dashy_show:      false
			preserve_volume: true
			volumes: {
				config: "pvc"
				data:   "pvc"
			}
			secret: {
				Caddyfile: {
					type:    "file"
					content: _fact.caddyfile_content
				}
			}
		}
		pod: _profile.rootless & {
			spec: containers: [{
				name:  "instance"
				image: "caddy"
				securityContext: capabilities: add: ["CAP_NET_BIND_SERVICE"]
				ports: [{
					containerPort: 80
					hostPort:      80
				}, {
					containerPort: 443
					hostPort:      443
				}, {
					containerPort: 443
					hostPort:      443
					protocol:      "UDP"
				}]
				volumeMounts: [{
					name:      "config"
					mountPath: "/config:U"
				}, {
					name:      "data"
					mountPath: "/data:U"
				}, {
					name:      "Caddyfile"
					readOnly:  true
					mountPath: "/etc/caddy/Caddyfile"
					subPath:   "Caddyfile"
				},
				]
			}]
		}
	}

	calibre: {
		param: {
			backup:                       true
			caddy_proxy:                  8080
			caddy_sso:                    true
			dashy_statusCheckAcceptCodes: 401
			volumes: {
				books:     "\(_fact.global_media)/Storage/Books/"
				config:    "./config/"
				ingest:    "./ingest/" // Set as calibre's automatic adding folder by service/calibre.yaml
				dl_config: "./dl_config/"
			}
		}
		pod: _profile.lsio & {
			spec: containers: [{
				name:  "web"
				image: "calibre"
				ports: [{
					// Used for the calibre wireless device connection
					containerPort: 9090
					hostPort:      59090
				}]
				volumeMounts: [{
					name:      "config"
					mountPath: "/config:z"
				}, {
					name:      "books"
					mountPath: "/books"
				}, {
					name:      "ingest"
					mountPath: "/config/ingest:z"
				}]
			}, {
				name:  "dl"
				image: "calibre-dl"
				env: [{
					name:  "PUID"
					value: "911"
				}, {
					name:  "PGID"
					value: "911"
				}, {
					name:  "FLASK_DEBUG"
					value: "false"
				}, {
					name:  "SUPPORTED_FORMATS"
					value: "epub,pdf,cbz,cbr"
				}]
				volumeMounts: [{
					name:      "ingest"
					mountPath: "/cwa-book-ingest:z"
				}, {
					name:      "dl_config"
					mountPath: "/config:z"
				}]
			}]
		}
	}

	calibre_sv: {
		param: {
			caddy_proxy:                  "http://calibre:8081"
			dashy_icon:                   "/favicon.png"
			dashy_statusCheckAcceptCodes: 401
		}
	}

	calibre_dl: {
		param: {
			caddy_proxy: "http://calibre:8084"
			caddy_sso:   true
			dashy_name:  "calibre-dl"
			dashy_icon:  "/favicon.ico"
		}
	}

	cockpit: {
		param: {
			caddy_proxy: "https://\(_fact.caddyfile_host_address):9090"
		}
	}

	// Already set to run as rootless in image build
	dashy: {
		param: {
			caddy_proxy: 8080
			caddy_sso:   true
			dashy_show:  false
			volumes: {
				node_modules: "pvc"
			}
			secret: {
				"conf.yml": {
					type: "file"
					content: yaml.Marshal({
						appConfig: {
							iconSize:    "large"
							layout:      "vertical"
							statusCheck: true
							theme:       "Material"
						}
						sections: [{
							name: "All"
							items: [
								for k, v in application
								if v.param.dashy_show && !list.Contains(["absent", "stopped"], v.param.state) {
									_title: string
									if v.param.dashy_name != _|_ {
										_title: v.param.dashy_name
									}
									if v.param.dashy_name == _|_ {
										_title: v.transform.applicationCanonName
									}
									_url_public: string | *"https://\(v.transform.applicationCanonName).\(_fact.server_domain)\(v.param.dashy_url_path)"
									if v.param.state == "started" {
										title: strings.ToTitle(_title)
										if v.param.dashy_icon == _|_ {
											icon: "hl-\(_title)"
										}
										if v.param.dashy_icon != _|_ {
											if strings.HasPrefix(v.param.dashy_icon, "/") {
												icon: "https://\(_title).\(_fact.server_domain)\(v.param.dashy_icon)"
											}
											if !strings.HasPrefix(v.param.dashy_icon, "/") {
												icon: v.param.dashy_icon
											}
										}
										if v.param.caddy_proxy != _|_ {
											if v.param.caddy_sso {
												statusCheckAllowInsecure: true
												statusCheckUrl:           v.transform.caddy_proxy_url
											}
											if !v.param.caddy_sso {
												statusCheckUrl: _url_public
											}
										}
										if v.param.dashy_statusCheckAcceptCodes != _|_ {
											statusCheckAcceptCodes: "\(v.param.dashy_statusCheckAcceptCodes)"
										}
										url: _url_public
									}
								},
							]
						}]
					})
				}
			}
		}

		pod: spec: containers: [{
			name:  "web"
			image: "dashy"
			volumeMounts: [{
				name:      "conf.yml"
				readOnly:  true
				mountPath: "/app/user-data/conf.yml"
				subPath:   "conf.yml"
			}]
		}]
	}

	ddns: {
		param: {
			staging:         false
			dashy_show:      false
			preserve_volume: true
			quadlet_kube_options: Network: "pasta" // Use pasta network instead of host since it can preserve the IP address from the host machine
			quadlet_unit_options: {
				Before: "caddy.service"
				// Runs caddy's image, built by caddy's .build unit. Wants rather than Requires:
				// a caddy restart restarts the build, which would restart ddns too
				Wants: "caddy-build.service"
				After: "caddy-build.service"
			}
			volumes: {
				config: "pvc"
				data:   "pvc"
			}
			secret: {
				Caddyfile: {
					type:    "file"
					content: """
					{
						dynamic_dns {
							provider porkbun {
								api_key \(_fact.porkbun_api_key)
								api_secret_key \(_fact.porkbun_api_secret_key)
							}
							domains {
								\(_fact.server_domain) *
							}
							check_interval 15m
							ttl 15m
						}
					}
					"""
				}
			}
		}

		// ddns has to be ran separately since caddy is ran inside a podman network, so it does not have the IP address of the host
		pod: _profile.rootless & {
			spec: containers: [{
				name:  "instance"
				image: "caddy"
				volumeMounts: [{
					name:      "config"
					mountPath: "/config:U"
				}, {
					name:      "data"
					mountPath: "/data:U"
				}, {
					name:      "Caddyfile"
					readOnly:  true
					mountPath: "/etc/caddy/Caddyfile"
					subPath:   "Caddyfile"
				}]
			}]
		}
	}

	// FileBrowser Quantum v2: https://filebrowserquantum.com/
	filebrowser: {
		param: {
			backup:      true
			caddy_proxy: 8080
			volumes: {
				// Holds database.sqlite (the image's FILEBROWSER_DATABASE_PATH default)
				data: "./data/"
				srv:  "\(_fact.global_media)/"
			}
			secret: {
				// Reset to this on every start
				admin_password: {
					type:    "env"
					content: _fact.filebrowser_admin_password
				}
				"config.yaml": {
					type: "file"
					content: yaml.Marshal({
						server: sources: [{
							path: "/srv"
							name: "Media"
							config: defaultEnabled: true
						}]
						auth: methods: password: {
							enabled:       true
							adminUsername: _fact.filebrowser_admin_user
						}
						http: {
							// Unprivileged port, so the old CAP_NET_BIND_SERVICE is not needed
							port:              8080
							externalUrl:       "https://filebrowser.\(_fact.server_domain)"
							trustProxyHeaders: true
						}
					})
				}
			}
		}
		// Run as the image's own user (uid 1000), see timetagger
		pod: {
			metadata: annotations: "io.podman.annotations.userns": "keep-id:uid=1000,gid=1000"
			spec: containers: [{
				name:  "web"
				image: "filebrowser"
				securityContext: {
					runAsUser:  1000
					runAsGroup: 1000
				}
				env: [{
					name:  "FILEBROWSER_CONFIG"
					value: "/home/filebrowser/config.yaml"
				}, {
					name: "FILEBROWSER_ADMIN_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "filebrowser"
						key:  "admin_password"
					}
				}]
				volumeMounts: [{
					name:      "srv"
					mountPath: "/srv"
				}, {
					name:      "data"
					mountPath: "/home/filebrowser/data:z"
				}, {
					name:      "config.yaml"
					readOnly:  true
					mountPath: "/home/filebrowser/config.yaml"
					subPath:   "config.yaml"
				}]
			}]
		}
	}

	flaresolverr: {
		param: dashy_show: false
		pod: _profile.rootless & {
			spec: containers: [{
				name:  "web"
				image: "flaresolverr"
			}]
		}
	}

	immich: {
		param: {
			backup:      true
			caddy_proxy: 2283
			volumes: {
				database:   "./database/"
				"ml-cache": "pvc"
				redis:      "pvc"
				upload:     "\(_fact.global_media)/Storage/Picture/Immich/"
			}
			secret: {
				database_password: {
					type:    "env"
					content: _fact.immich_database_password
				}
				jwt_secret: {
					type:    "env"
					content: _fact.immich_jwt_secret
				}
			}
		}

		pod: _profile.rootless_userns & {
			spec: containers: list.Concat([[{
				name:  "postgres"
				image: "immich-postgres"
				env: [{
					name:  "POSTGRES_DB"
					value: "immich"
				}, {
					name:  "POSTGRES_USER"
					value: "immich"
				}, {
					name:  "POSTGRES_INITDB_ARGS"
					value: "--data-checksums"
				}, {
					name: "POSTGRES_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "immich"
						key:  "database_password"
					}
				}]
				volumeMounts: [{
					name:      "database"
					mountPath: "/var/lib/postgresql:U,z"
				}]
			}], [if param.postgres_action == "none" for v in [{
				name:  "redis"
				image: "immich-redis"
				volumeMounts: [{
					name:      "redis"
					mountPath: "/data:U"
				}]
			}, {
				name:  "server"
				image: "immich-server"
				env: [{
					name:  "DB_DATABASE_NAME"
					value: "immich"
				}, {
					name:  "DB_HOSTNAME"
					value: "localhost"
				}, {
					name:  "DB_USERNAME"
					value: "immich"
				}, {
					name:  "NODE_ENV"
					value: "production"
				}, {
					name:  "REDIS_HOSTNAME"
					value: "localhost"
				}, {
					name: "JWT_SECRET"
					valueFrom: secretKeyRef: {
						name: "immich"
						key:  "jwt_secret"
					}
				}, {
					name: "DB_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "immich"
						key:  "database_password"
					}
				}]
				volumeMounts: [{
					name:      "upload"
					mountPath: "/usr/src/app/upload"
				}]
			}, {
				name:  "machine-learning"
				image: "immich-machine-learning"
				env: [{
					name:  "NODE_ENV"
					value: "production"
				}]
				volumeMounts: [{
					name:      "upload"
					mountPath: "/usr/src/app/upload"
				}, {
					name:      "ml-cache"
					mountPath: "/cache:U"
				}]
			}] {v}]])
		}
	}

	// Nvidia does not work with userns=keep-id
	jellyfin: {
		param: {
			backup:      true
			caddy_proxy: 8096
			volumes: {
				cache:  "./cache/"
				config: "./config/"
				media:  "\(_fact.global_media)/"
			}
		}
		pod: spec: containers: [_profile.gpu & {
			name:  "web"
			image: "jellyfin"
			volumeMounts: [{
				name:      "cache"
				mountPath: "/cache:z"
			}, {
				name:      "config"
				mountPath: "/config:z"
			}, {
				name:      "media"
				mountPath: "/home"
			}]
		}]
	}

	jdownloader: {
		param: {
			// Off: the unit and its files are removed, the volumes are kept
			state:       "absent"
			backup:      true
			caddy_proxy: 5800
			volumes: {
				config: "./config/"
				output: "\(_fact.global_download)/"
			}
		}
		pod: _profile.lsio & {
			spec: containers: [{
				name:  "web"
				image: "jdownloader"
				// https://github.com/jlesage/docker-jdownloader-2/blob/0091b8358fccea902af05fa29d05f567f073543b/rootfs/etc/cont-init.d/55-jdownloader2.sh
				// https://github.com/jlesage/docker-baseimage-gui#taking-ownership-of-a-directory
				env: [{
					name:  "USER_ID"
					value: "911"
				}, {
					name:  "GROUP_ID"
					value: "911"
				}]
				volumeMounts: [{
					name:      "config"
					mountPath: "/config:z"
				}, {
					name:      "output"
					mountPath: "/output"
				}]
			}]
		}
	}

	// https://github.com/junkerderprovinz/knightloader
	knightloader: {
		param: {
			backup:      true
			caddy_proxy: 8749
			// The app's own favicon, which it serves without a login
			dashy_icon: "/favicon.ico"
			volumes: {
				data: "./data/"
				// Where the downloads land, like jdownloader's output
				downloads: "\(_fact.global_download)/"
			}
			// Seals the passwords and secrets in the data directory: it won't start on a
			// data directory sealed with another key
			secret: KL_APP_KEY: {
				type:    "env"
				content: _fact.knightloader_app_key
			}
		}
		pod: _profile.rootless_userns & {
			spec: containers: [{
				name:  "web"
				image: "knightloader"
				env: [{
					name: "KL_APP_KEY"
					valueFrom: secretKeyRef: {
						name: "knightloader"
						key:  "KL_APP_KEY"
					}
				}]
				volumeMounts: [{
					name:      "data"
					mountPath: "/data:U,z"
				}, {
					name:      "downloads"
					mountPath: "/data/downloads"
				}]
			}]
		}
	}

	kavita: {
		param: {
			backup:      true
			caddy_proxy: 5000
			caddy_rewrite: [{
				src:  "/"
				dest: "/login"
			}]
			volumes: {
				config: "./data/"
				home:   "\(_fact.global_media)/"
			}
		}
		pod: _profile.lsio & {
			spec: containers: [{
				name:  "web"
				image: "kavita"
				volumeMounts: [{
					name:      "config"
					mountPath: "/config:z"
				}, {
					name:      "home"
					mountPath: "/home:ro"
				}]
			}]
		}
	}

	koreader: {
		param: {
			backup:                       true
			caddy_proxy:                  3000
			caddy_sso:                    true
			dashy_statusCheckAcceptCodes: 401
			dashy_icon:                   "/favicon.ico"
			volumes: {
				config: "./data/"
			}
		}
		pod: {
			spec: containers: [_profile.gpu & {
				name:  "web"
				image: "koreader"
				env: [{
					name:  "PUID"
					value: "0"
				}, {
					name:  "PGID"
					value: "0"
				}, {
					name:  "SELKIES_FRAMERATE"
					value: "30"
				}]
				volumeMounts: [{
					name:      "config"
					mountPath: "/config:z"
				}]
				securityContext: capabilities: add: ["CAP_NET_RAW"]
			}]}
	}

	librespeed: {
		_
		param: caddy_proxy: 80
		pod: spec: containers: [{
			name:  "web"
			image: "librespeed"
		}]
	}

	lidarr: {
		param: {
			backup:      true
			caddy_proxy: 8686
			volumes: {
				config: "./web/config/"
				home:   "\(_fact.global_media)/"
			}
		}
		pod: _profile.lsio & {
			spec: containers: [{
				name:  "web"
				image: "lidarr"
				volumeMounts: [{
					name:      "home"
					mountPath: "/home"
				}, {
					name:      "config"
					mountPath: "/config:z"
				}]
			}]
		}
	}

	miniflux: {
		param: {
			backup:      true
			caddy_proxy: 8080
			volumes: {
				database: "./database/"
			}
			secret: {
				miniflux_postgres_password: {
					type:    "env"
					content: _fact.miniflux_postgres_password
				}
				miniflux_admin_password: {
					type:    "env"
					content: _fact.miniflux_admin_password
				}
				miniflux_database_url: {
					type:    "env"
					content: "postgres://miniflux:\(_fact.miniflux_postgres_password)@localhost:5432/miniflux?sslmode=disable"
				}
			}
		}
		pod: _profile.rootless_userns & {
			spec: containers: list.Concat([[{
				name:  "postgres"
				image: "miniflux-postgres"
				env: list.Concat([[{
					name:  "POSTGRES_USER"
					value: "miniflux"
				}], [{
					name: "POSTGRES_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "miniflux"
						key:  "miniflux_postgres_password"
					}
				}]])
				volumeMounts: [{
					name:      "database"
					mountPath: "/var/lib/postgresql:z"
				}]
			}], [if param.postgres_action == "none" for v in [{
				name:  "web"
				image: "miniflux"
				env: list.Concat([[{
					name:  "RUN_MIGRATIONS"
					value: "1"
				}, {
					name:  "CREATE_ADMIN"
					value: "1"
				}, {
					name:  "ADMIN_USERNAME"
					value: "admin"
				}], [{
					name: "ADMIN_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "miniflux"
						key:  "miniflux_admin_password"
					}
				}, {
					name: "DATABASE_URL"
					valueFrom: secretKeyRef: {
						name: "miniflux"
						key:  "miniflux_database_url"
					}
				}]])
			}] {v}]])
		}
	}

	// https://github.com/RFLundgren/navidrome-mood-plugin
	// The audio analysis the navidrome mood-playlists plugin calls (essentia can't run in the
	// plugin's WASM). Keep its version with the plugin's, in dependencies.yaml
	mood_analyzer: {
		param: {
			dashy_show: false
			volumes: {
				// The library navidrome serves, at the same path (/music) the plugin sends
				music: "\(_fact.global_media)/Storage/music-grabber/"
			}
		}
		pod: _profile.rootless_userns & {
			spec: containers: [{
				name:  "web"
				image: "mood-analyzer"
				volumeMounts: [{
					name:      "music"
					mountPath: "/music:ro"
				}]
			}]
		}
	}

	// https://github.com/dbv111m/musicgrabber
	musicgrabber: {
		param: {
			backup:      true
			caddy_proxy: 8080
			// Its own login is optional, so keep it behind the SSO like the other downloaders
			caddy_sso: true
			// selfh.st icon (no homelab dashboard-icons one exists)
			dashy_icon: "sh-music-grabber"
			volumes: {
				data: "./data/"
				// The library navidrome serves, so downloads show up there on its next scan
				music: "\(_fact.global_media)/Storage/music-grabber/"
				// slskd's completed downloads, which musicgrabber copies into the library
				slskd: "\(_fact.global_media)/Storage/slskd/"
			}
			secret: {
				navidrome_password: {
					type:    "env"
					content: _fact.navidrome_musicgrabber_password
				}
				slskd_username: {
					type:    "env"
					content: _fact.slskd_user
				}
				slskd_password: {
					type:    "env"
					content: _fact.slskd_password
				}
				// Only when set: an empty value would override the key it has built in
				if _fact.acoustid_api_key != "" {
					acoustid_api_key: {
						type:    "env"
						content: _fact.acoustid_api_key
					}
				}
			}
		}
		pod: _profile.rootless_userns & {
			spec: containers: [{
				name:  "web"
				image: "musicgrabber"
				// Rescan navidrome after downloads and check it for duplicates, as the
				// admin user service/navidrome.yaml creates
				env: [{
					// ReplayGain 2.0 tags only, the audio is never re-encoded
					name:  "ENABLE_REPLAYGAIN"
					value: "true"
				}, {
					// Settings > Deezer Album Fallback and MusicBrainz Metadata, both off (as
					// variables they override the settings page)
					name:  "ENABLE_DEEZER_METADATA"
					value: "false"
				}, {
					name:  "ENABLE_MUSICBRAINZ"
					value: "false"
				}, {
					// Retag defaults (Settings > Retag): replace every MusicBrainz ID, replace the
					// artist names with the artist's English or Latin-script alias (the credited
					// name when there is none), and replace the cover. Anything left out takes the
					// built-in default
					name: "RETAG_DEFAULT_POLICY"
					value: json.Marshal({
						musicbrainz_albumid:        "overwrite"
						musicbrainz_releasegroupid: "overwrite"
						musicbrainz_albumartistid:  "overwrite"
						musicbrainz_trackid:        "overwrite"
						musicbrainz_releasetrackid: "overwrite"
						musicbrainz_artistid:       "overwrite"
						isrc:                       "overwrite"
						artist:                     "overwrite"
						albumartist:                "overwrite"
						cover:                      "replace"
						names:                      "alias"
					})
				}, {
					name:  "NAVIDROME_URL"
					value: "http://navidrome:4533"
				}, {
					name:  "NAVIDROME_USER"
					value: "musicgrabber"
				}, {
					name: "NAVIDROME_PASS"
					valueFrom: secretKeyRef: {
						name: "musicgrabber"
						key:  "navidrome_password"
					}
				}, {
					// Search sources: only YouTube, Soulseek (below) and Zarz are on, with the
					// health checks that take a failing one out of the search. As variables they
					// override the Settings page
					name:  "SOURCE_SOULSEEK_ENABLED"
					value: "true"
				}, {
					name:  "SOURCE_YOUTUBE_ENABLED"
					value: "true"
				}, {
					name:  "SOURCE_ZARZ_ENABLED"
					value: "true"
				}, {
					name:  "SOURCE_SOUNDCLOUD_ENABLED"
					value: "false"
				}, {
					name:  "SOURCE_ZVU4NO_ENABLED"
					value: "false"
				}, {
					name:  "SOURCE_FREEMP3CLOUD_ENABLED"
					value: "false"
				}, {
					name:  "SOURCE_JIOSAAVN_ENABLED"
					value: "false"
				}, {
					name:  "SOURCE_MONOCHROME_ENABLED"
					value: "false"
				}, {
					name:  "SOURCE_PROWLARR_ENABLED"
					value: "false"
				}, {
					name:  "SOURCE_TORRENTS_ENABLED"
					value: "false"
				}, {
					name:  "SOURCE_HEALTH_CHECKS_ENABLED"
					value: "true"
				}, {
					name:  "SLSKD_URL"
					value: "http://slskd:5030"
				}, {
					name: "SLSKD_USER"
					valueFrom: secretKeyRef: {
						name: "musicgrabber"
						key:  "slskd_username"
					}
				}, {
					name: "SLSKD_PASS"
					valueFrom: secretKeyRef: {
						name: "musicgrabber"
						key:  "slskd_password"
					}
				}, {
					// Where slskd's downloads are mounted here
					name:  "SLSKD_DOWNLOADS_PATH"
					value: "/downloads"
				}, {
					// Convert what it downloads to Opus, leaving sources that are already lossy
					// as they came. Songs already in the library are not touched
					name:  "DEFAULT_CONVERT_AUDIO"
					value: "true"
				}, {
					name:  "AUDIO_FORMAT"
					value: "opus"
				}, {
					name:  "OPUS_BITRATE"
					value: "160k"
				}, {
					name:  "CONVERT_LOSSLESS_ONLY"
					value: "true"
				}, {
					// Files whose tags are changed in place must not be taken for a missing file
					// by the refresh of a watched playlist, and downloaded again
					name:  "REDOWNLOAD_MISSING_FILES"
					value: "false"
				}, if _fact.acoustid_api_key != "" {
					// The key of the AcoustID application, for the fingerprint lookups
					name: "ACOUSTID_API_KEY"
					valueFrom: secretKeyRef: {
						name: "musicgrabber"
						key:  "acoustid_api_key"
					}
				}]
				volumeMounts: [{
					name:      "data"
					mountPath: "/data:U,z"
				}, {
					name:      "music"
					mountPath: "/music"
				}, {
					name:      "slskd"
					mountPath: "/downloads:ro"
				}]
			}]}
	}

	navidrome: {
		param: {
			backup:      true
			caddy_proxy: 4533
			volumes: {
				data:  "./data/"
				music: "\(_fact.global_media)//Storage/music-grabber/"
			}
		}
		pod: _profile.userns_share & {
			spec: containers: [{
				name:  "web"
				image: "navidrome"
				env: [{
					name:  "ND_BASEURL"
					value: ""
				}, {
					name:  "ND_LOGLEVEL"
					value: "info"
				}, {
					name:  "ND_SESSIONTIMEOUT"
					value: "24h"
				}, {
					// The plugins in <data>/plugins are installed by service/navidrome.py
					name:  "ND_PLUGINS_ENABLED"
					value: "true"
				}, {
					name:  "ND_PLUGINS_AUTORELOAD"
					value: "true"
				}]
				volumeMounts: [{
					name:      "data"
					mountPath: "/data:z"
				}, {
					name:      "music"
					mountPath: "/music:ro"
				}]
			}]}
	}

	nextcloud: {
		param: {
			backup:      true
			caddy_proxy: 80
			volumes: {
				data:     "./web/data/"
				database: "./db/data/"
				redis:    "pvc"
				storage:  "./web/storage/"
			}
			secret: {
				postgres_password: {
					type:    "env"
					content: _fact.nextcloud_postgres_password
				}
				redis_password: {
					type:    "env"
					content: _fact.nextcloud_redis_password
				}
			}
		}

		pod: {
			metadata: annotations: "io.podman.annotations.userns": "keep-id:uid=33,gid=33"
			spec: containers: list.Concat([[{
				name:  "postgres"
				image: "nextcloud-postgres"
				securityContext: {
					runAsUser:  33
					runAsGroup: 33
				}
				env: list.Concat([[{
					name:  "POSTGRES_DB"
					value: "nextcloud"
				}, {
					name:  "POSTGRES_USER"
					value: "postgres"
				}], [{
					name: "POSTGRES_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "nextcloud"
						key:  "postgres_password"
					}
				}]])
				volumeMounts: [{
					name:      "database"
					mountPath: "/var/lib/postgresql:U,z"
				}]
			}], [if param.postgres_action == "none" for v in [{
				name:  "web"
				image: "nextcloud"
				securityContext: {
					runAsUser:  0
					runAsGroup: 0
				}
				env: list.Concat([[{
					name:  "OVERWRITEPROTOCOL"
					value: "https"
				}, {
					name:  "POSTGRES_DB"
					value: "nextcloud"
				}, {
					name:  "POSTGRES_HOST"
					value: "localhost:5432"
				}, {
					name:  "POSTGRES_USER"
					value: "postgres"
				}, {
					name:  "REDIS_HOST"
					value: "localhost"
				}], [{
					name: "POSTGRES_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "nextcloud"
						key:  "postgres_password"
					}
				}, {
					name: "REDIS_HOST_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "nextcloud"
						key:  "redis_password"
					}
				}]])
				volumeMounts: [{
					name:      "data"
					mountPath: "/var/www/html:z"
				}, {
					name:      "storage"
					mountPath: "/var/www/html/data:z"
				}]
			}, {
				name:  "redis"
				image: "nextcloud-redis"
				args: ["redis-server", "--requirepass", _fact.nextcloud_redis_password]
				volumeMounts: [{
					name:      "redis"
					mountPath: "/data:U"
				}]
			}, {
				name:  "office"
				image: "nextcloud-office"
				env: [{
					name:  "server_name"
					value: "nextcloud-office.\(_fact.server_domain)"
				}, {
					name:  "aliasgroup1"
					value: "nextcloud.\(_fact.server_domain)"
				}, {
					// https://sdk.collaboraonline.com/docs/installation/Proxy_settings.html#reverse-proxy-settings-in-apache2-config-ssl-termination
					name:  "extra_params"
					value: "--o:ssl.enable=false --o:ssl.termination=true"
				}]
				securityContext: {
					capabilities: add: ["MKNOD"]
				}
			}] {v}], [if _fact.debug {
				name:  "adminer"
				image: "docker.io/adminer"
				ports: [{
					containerPort: 8080
					hostPort:      38080
				}]
			}]])
		}
	}

	nextcloud_office: {
		param: {
			caddy_proxy: "http://nextcloud:9980"
			dashy_show:  false
		}
	}

	paperless: {
		param: {
			backup:      true
			caddy_proxy: 8000
			quadlet_build_options: PodmanArgs: "--build-arg=INSTALL_LANGUAGE=\(_fact.paperless_ocr_languages)"
			volumes: {
				consume:  "./webserver/consume/"
				data:     "./webserver/data/"
				database: "./database/data/"
				export:   "./webserver/export/"
				media:    "./webserver/media/"
				redis:    "pvc"
			}
			secret: {
				paperless_dbpass: {
					type:    "env"
					content: _fact.paperless_dbpass
				}
				paperless_ocr_language: {
					type:    "env"
					content: _fact.paperless_ocr_language
				}
				paperless_secret_key: {
					type:    "env"
					content: _fact.paperless_secret_key
				}
				paperless_url: {
					type:    "env"
					content: "https://paperless.\(_fact.server_domain)"
				}
			}
		}

		pod: _profile.rootless_userns & {
			spec: containers: list.Concat([[{
				name:  "postgres"
				image: "paperless-postgres"
				env: [{
					name:  "POSTGRES_DB"
					value: "paperless"
				}, {
					name:  "POSTGRES_USER"
					value: "paperless"
				}, {
					name: "POSTGRES_PASSWORD"
					valueFrom: secretKeyRef: {
						name: "paperless"
						key:  "paperless_dbpass"
					}
				}]
				volumeMounts: [{
					name:      "database"
					mountPath: "/var/lib/postgresql:U,z"
				}]
			}], [if param.postgres_action == "none" for v in [{
				name:  "redis"
				image: "paperless-redis"
				volumeMounts: [{
					name:      "redis"
					mountPath: "/data:U"
				}]
			}, {
				name:  "gotenberg"
				image: "paperless-gotenberg"
				args: [
					"gotenberg",
					"--chromium-disable-javascript=true",
					"--chromium-allow-list=file:///tmp/.*",
				]
			}, {
				name:  "tika"
				image: "paperless-tika"
			}, {
				// https://bugs.debian.org/cgi-bin/bugreport.cgi?bug=682407
				// Huge picture will cause gs to crash
				// TODO: We need to be able to adjust the -r value of gs, but currently I'm not sure how to do it on ocrmypdf
				name:  "webserver"
				image: "paperless-ngx"
				env: list.Concat([[{
					name:  "PAPERLESS_DBHOST"
					value: "localhost"
				}, {
					name:  "PAPERLESS_OCR_SKIP_ARCHIVE_FILE"
					value: "always"
				}, {
					name:  "PAPERLESS_REDIS"
					value: "redis://localhost:6379"
				}, {
					name:  "PAPERLESS_TIKA_ENABLED"
					value: "1"
				}, {
					name:  "PAPERLESS_TIKA_ENDPOINT"
					value: "http://localhost:9998"
				}, {
					name:  "PAPERLESS_TIKA_GOTENBERG_ENDPOINT"
					value: "http://localhost:3000"
				}], [{
					name: "PAPERLESS_DBPASS"
					valueFrom: secretKeyRef: {
						name: "paperless"
						key:  "paperless_dbpass"
					}
				}, {
					name: "PAPERLESS_OCR_LANGUAGE"
					valueFrom: secretKeyRef: {
						name: "paperless"
						key:  "paperless_ocr_language"
					}
				}, {
					name: "PAPERLESS_SECRET_KEY"
					valueFrom: secretKeyRef: {
						name: "paperless"
						key:  "paperless_secret_key"
					}
				}, {
					name: "PAPERLESS_URL"
					valueFrom: secretKeyRef: {
						name: "paperless"
						key:  "paperless_url"
					}
				}]])
				// Do not chown paperless volume as it is chowned by the container process
				volumeMounts: [{
					name:      "consume"
					mountPath: "/usr/src/paperless/consume:U,z"
				}, {
					name:      "data"
					mountPath: "/usr/src/paperless/data:U,z"
				}, {
					name:      "export"
					mountPath: "/usr/src/paperless/export:U,z"
				}, {
					name:      "media"
					mountPath: "/usr/src/paperless/media:U,z"
				}]
			}] {v}]])
		}
	}

	prowlarr: {
		param: {
			backup:      true
			caddy_proxy: 9696
			volumes: config: "./web/config/"
		}
		pod: _profile.lsio & {
			spec: containers: [{
				name:  "web"
				image: "prowlarr"
				volumeMounts: [{
					name:      "config"
					mountPath: "/config:z"
				}]
			}]
		}
	}

	pymedusa: {
		param: {
			backup:      true
			caddy_sso:   true
			caddy_proxy: 8081
			dashy_icon:  "favicon-local"
			volumes: {
				config: "./web/config/"
				home:   "\(_fact.global_media)/"
			}
		}
		pod: {
			spec: containers: [{
				name:  "web"
				image: "pymedusa"
				volumeMounts: [{
					name:      "home"
					mountPath: "/home"
				}, {
					name:      "config"
					mountPath: "/config:z"
				}]
			}]
		}
	}

	radarr: {
		param: {
			backup:      true
			caddy_proxy: 7878
			volumes: {
				config: "./web/config/"
				home:   "\(_fact.global_media)/"
			}
		}
		pod: _profile.lsio & {
			spec: containers: [{
				name:  "web"
				image: "radarr"
				volumeMounts: [{
					name:      "home"
					mountPath: "/home"
				}, {
					name:      "config"
					mountPath: "/config:z"
				}]
			}]
		}
	}

	samba: {
		param: {
			dashy_show: false
			quadlet_kube_options: Network: "pasta"
			volumes: {
				storage: "\(_fact.global_storage)/"
			}
			secret: {
				"ACCOUNT_\(_fact.host.user)": {
					type:    "env"
					content: _fact.samba_password
				}
			}
		}

		pod: _profile.lsio & {
			spec: containers: [{
				name:  "instance"
				image: "samba"
				ports: [{
					containerPort: 445
					hostPort:      445
				}]
				env: list.Concat([[{
					name:  "AVAHI_DISABLE"
					value: "1"
				}, {
					name:  "SAMBA_GLOBAL_CONFIG_case_SPACE_sensitive"
					value: "yes"
				}, {
					name:  "UID_\(_fact.host.user)"
					value: "911"
				}, {
					name:  "WSDD2_DISABLE"
					value: "1"
				}], [for k, v in param.volumes {
					name:  "SAMBA_VOLUME_CONFIG_\(k)"
					value: "[\(k)]; path=/shares/\(k); valid users = \(_fact.host.user); guest ok = no; read only = no; browseable = yes;"
				}], [{
					name: "ACCOUNT_\(_fact.host.user)"
					valueFrom: secretKeyRef: {
						name: "samba"
						key:  "ACCOUNT_\(_fact.host.user)"
					}}]])
				volumeMounts: [{
					name:      "storage"
					mountPath: "/shares/storage"
				}]
			}]
		}
	}

	scrutiny: {
		param: {
			become:      true
			caddy_sso:   true
			caddy_proxy: scrutiny_port
			volumes: {
				udev:   "/run/udev/"
				device: "/dev/"
			}
			secret: {
				"scrutiny.yaml": {
					type: "file"
					content: yaml.Marshal({
						notify: {
							urls: [
								"discord://\(_fact.scrutiny_discord_token)@\(_fact.scrutiny_discord_channel)",
							]
						}
					})
				}
			}
		}

		pod: spec: {
			containers: [{
				name:  "web"
				image: "scrutiny"
				ports: [{
					containerPort: 8080
					hostPort:      scrutiny_port
				}]
				volumeMounts: [{
					name:      "udev"
					mountPath: "/run/udev:ro"
				}, {
					name:      "scrutiny.yaml"
					readOnly:  true
					mountPath: "/opt/scrutiny/config/scrutiny.yaml"
					subPath:   "scrutiny.yaml"
				}, {
					name:      "device"
					mountPath: "/dev/"
				}]
				securityContext: {
					// Required for nvme drives to work: https://github.com/containers/podman/issues/17833
					privileged: true
				}
			}]
		}
	}

	// https://github.com/slskd/slskd
	// Soulseek client musicgrabber searches and downloads through. The Soulseek account is
	// created by its first login, so its credentials are only generated, not registered
	slskd: {
		param: {
			backup:      true
			caddy_proxy: 5030
			// homelab dashboard-icons
			dashy_icon: "hl-slskd"
			volumes: {
				config: "./config/"
				// Completed downloads, which musicgrabber reads at the same path
				downloads: "\(_fact.global_media)/Storage/slskd/"
			}
			secret: {
				SLSKD_SLSK_USERNAME: {
					type:    "env"
					content: _fact.slskd_soulseek_user
				}
				SLSKD_SLSK_PASSWORD: {
					type:    "env"
					content: _fact.slskd_soulseek_password
				}
				// The web UI and API login, musicgrabber's too
				SLSKD_USERNAME: {
					type:    "env"
					content: _fact.slskd_user
				}
				SLSKD_PASSWORD: {
					type:    "env"
					content: _fact.slskd_password
				}
			}
		}
		pod: _profile.rootless_userns & {
			spec: containers: [{
				name:  "web"
				image: "slskd"
				env: [for key in ["SLSKD_SLSK_USERNAME", "SLSKD_SLSK_PASSWORD", "SLSKD_USERNAME", "SLSKD_PASSWORD"] {
					name: key
					valueFrom: secretKeyRef: {
						name:  "slskd"
						"key": key
					}
				}, {
					name:  "SLSKD_DOWNLOADS_DIR"
					value: "/downloads"
				}, {
					// Incomplete files stay in the app dir, off the folder musicgrabber reads
					name:  "SLSKD_INCOMPLETE_DIR"
					value: "/app/incomplete"
				}]
				volumeMounts: [{
					name:      "config"
					mountPath: "/app:U,z"
				}, {
					name:      "downloads"
					mountPath: "/downloads"
				}]
			}]
		}
	}

	speedtest: {
		param: {
			caddy_proxy: 80
			dashy_icon:  "favicon-local"
			volumes: {
				config: "./config/"
				db:     "./db/data/"
			}
			secret: {
				speedtest_app_key: {
					type:    "env"
					content: _fact.speedtest_app_key
				}
			}
		}

		pod: _profile.lsio & {
			spec: containers: [{
				name:  "web"
				image: "speedtest"
				env: [{
					name:  "DB_CONNECTION"
					value: "sqlite"
				}, {
					name:  "DISPLAY_TIMEZONE"
					value: _fact.host.timezone
				}, {
					name:  "SPEEDTEST_SCHEDULE"
					value: "0 * * * *"
				}, {
					name:  "PRUNE_RESULTS_OLDER_THAN"
					value: "365"
				}, {
					name: "APP_KEY"
					valueFrom: secretKeyRef: {
						name: "speedtest"
						key:  "speedtest_app_key"
					}
				}]
				volumeMounts: [{
					name:      "config"
					mountPath: "/config:z"
				}]
			}]
		}
	}

	syncthing: {
		param: {
			backup:      true
			caddy_proxy: 8384
			caddy_sso:   true
			quadlet_kube_options: Network: "pasta"
			volumes: {
				data: "./"
			}
		}
		transform: volumes: koreader: {
			type: "absolutePathDir"
			value: path.Join([application.koreader.transform.volumes.config.value, "book"])
		}
		pod: _profile.userns_share & {
			spec: containers: [{
				name:  "web"
				image: "syncthing"
				// https://docs.syncthing.net/users/firewall.html
				ports: [{
					containerPort: 8384
					hostPort:      8384
				}, {
					containerPort: 22000
					hostPort:      22000
					protocol:      "TCP"
				}, {
					containerPort: 22000
					hostPort:      22000
					protocol:      "UDP"
				}, {
					containerPort: 21027
					hostPort:      21027
					protocol:      "UDP"
				}]
				volumeMounts: [{
					name:      "data"
					mountPath: "/var/syncthing:z"
				}, {
					name:      "koreader"
					mountPath: "/config/book:z"
				}]
			}]
		}
	}

	timetagger: {
		param: {
			backup:         true
			caddy_proxy:    8080
			dashy_url_path: "/timetagger/app/"
			secret: {
				cred: {
					type:    "env"
					content: _fact.timetagger_cred
				}
			}
			volumes: {
				data: "./"
			}
		}
		// Run as the image's own user (uid 1000) rather than the host uid: its
		// python packages and data dir live under that user's home, so any other
		// uid (e.g. 1001 on staging) fails with "No module named 'jwt'"
		pod: {
			metadata: annotations: "io.podman.annotations.userns": "keep-id:uid=1000,gid=1000"
			spec: containers: [{
				securityContext: {
					runAsUser:  1000
					runAsGroup: 1000
				}
				name:  "web"
				image: "timetagger"
				env: [{
					name:  "TIMETAGGER_BIND"
					value: "0.0.0.0:8080"
				}, {
					name: "TIMETAGGER_CREDENTIALS"
					valueFrom: secretKeyRef: {
						name: "timetagger"
						key:  "cred"
					}
				}]
				volumeMounts: [{
					name:      "data"
					mountPath: "/home/timetagger/_timetagger:z"
				}]
			}]
		}
	}

	transmission: {
		param: {
			backup:                       true
			caddy_proxy:                  9091
			dashy_statusCheckAcceptCodes: 401
			quadlet_kube_options: Network: "pasta" // https://github.com/containers/podman/issues/23739#issuecomment-2310186061
			volumes: {
				home:   "\(_fact.global_media)/"
				config: "./web/config/"
			}
			secret: {
				USER: {
					type:    "env"
					content: _fact.transmission_user
				}
				PASS: {
					type:    "env"
					content: _fact.transmission_password
				}
			}
		}

		pod: _profile.lsio & {
			spec: {
				containers: [{
					name:  "web"
					image: "transmission"
					env: [{
						name: "USER"
						valueFrom: secretKeyRef: {
							name: "transmission"
							key:  "USER"
						}}, {
						name: "PASS"
						valueFrom: secretKeyRef: {
							name: "transmission"
							key:  "PASS"
						}
					}]
					ports: [
						{
							containerPort: 9091
							hostPort:      9091
						},
						{
							containerPort: 51413
							hostPort:      51413
						}, {
							containerPort: 51413
							hostPort:      51413
							protocol:      "UDP"
						}]
					volumeMounts: [{
						name:      "home"
						mountPath: "/home"
					}, {
						name:      "config"
						mountPath: "/config:z"
					}]
				}]
			}
		}
	}

	trilium: {
		param: {
			backup:      true
			caddy_proxy: 8080
			volumes: {
				data: "./data/"
			}
		}
		pod: {
			metadata: annotations: "io.podman.annotations.userns": "keep-id:uid=1000,gid=1000"
			spec: containers: [{
				name:  "web"
				image: "trilium"
				securityContext: {
					runAsUser:  0
					runAsGroup: 0
				}
				volumeMounts: [{
					name:      "data"
					mountPath: "/home/node/trilium-data:z"
				}]
			}]
		}
	}

	wealthfolio: {
		param: {
			caddy_proxy: 8088
			dashy_icon:  "/logo.png"
			volumes: {
				data: "./data/"
			}
			secret: {
				WF_SECRET_KEY: {
					type:    "env"
					content: _fact.wealthfolio_secret_key
				}
				WF_AUTH_PASSWORD_HASH: {
					type:    "env"
					content: _fact.wealthfolio_auth_password_hash
				}
			}
		}

		pod: _profile.rootless_userns & {
			spec: containers: [{
				name:  "web"
				image: "wealthfolio"
				env: [{
					name:  "WF_DB_PATH"
					value: "/data/wealthfolio.db"
				}, {
					name: "WF_SECRET_KEY"
					valueFrom: secretKeyRef: {
						name: "wealthfolio"
						key:  "WF_SECRET_KEY"
					}
				}, {
					name: "WF_AUTH_PASSWORD_HASH"
					valueFrom: secretKeyRef: {
						name: "wealthfolio"
						key:  "WF_AUTH_PASSWORD_HASH"
					}
				}, {
					name:  "WF_CORS_ALLOW_ORIGINS"
					value: "https://wealthfolio.\(_fact.server_domain)"
				}]
				volumeMounts: [{
					name:      "data"
					mountPath: "/data:z"
				}]
			},
			]
		}
	}

	wol: {
		param: {
			caddy_proxy: 8089
			caddy_sso:   true
			dashy_icon:  "mdi-power"
			secret: {
				WOLWEBBCASTIP: {
					type:    "env"
					content: _fact.wol_bcast_ip
				}
				"devices.json": {
					type:    "file"
					content: json.Marshal(_fact.wol_config_devices)
				}
			}
		}

		pod: _profile.rootless & {
			spec: {
				hostNetwork: true
				containers: [{
					name:  "web"
					image: "wol"
					env: [{
						name:  "WOLWEBVDIR"
						value: "/"
					}, {
						name: "WOLWEBBCASTIP"
						valueFrom: secretKeyRef: {
							name: "wol"
							key:  "WOLWEBBCASTIP"
						}
					}]
					volumeMounts: [{
						name:      "devices.json"
						readOnly:  true
						mountPath: "/wolweb/devices.json"
						subPath:   "devices.json"
					}]
				}]
			}
		}
	}
}

restic_backup_paths: "\(_fact.global_volume_path) \(application.immich.transform.volumes.upload.value)"
restic_env: {
	B2_ACCOUNT_ID:     _fact.restic_b2_account_id
	B2_ACCOUNT_KEY:    _fact.restic_b2_account_key
	RESTIC_PASSWORD:   _fact.restic_password
	RESTIC_REPOSITORY: "\(_fact.restic_repository)"
	RESTIC_CACHE_DIR:  "/etc/restic/cache"
}
restic_exclude_file: "/etc/restic/exclude"
restic_keep_daily:   "3"
restic_keep_weekly:  "1"
restic_keep_monthly: "1"
restic_env_path:     "/etc/restic/restic.env"

scrutiny_port: 18080

snapper_configs: list.Concat([[
	for disk in _fact.disks.storage.disks_list {
		path: "\(_fact.global_disks_storage_path)/\(disk)"
		name: disk
		vars: {
			ALLOW_USERS:      _fact.host.user
			ALLOW_GROUPS:     _fact.host.user
			SYNC_ACL:         true
			TIMELINE_CREATE:  false
			TIMELINE_CLEANUP: false
		}
	},
], [{
	path: "/home"
	name: "home"
	vars: {
		ALLOW_USERS:            _fact.host.user
		ALLOW_GROUPS:           _fact.host.user
		SYNC_ACL:               true
		TIMELINE_LIMIT_HOURLY:  "6"
		TIMELINE_LIMIT_DAILY:   "7"
		TIMELINE_LIMIT_WEEKLY:  "0"
		TIMELINE_LIMIT_MONTHLY: "0"
		TIMELINE_LIMIT_YEARLY:  "0"
	}
}]])
