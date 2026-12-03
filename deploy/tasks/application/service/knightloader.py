"""The instance password, which KnightLoader has no setting for: it is set through the API
the web UI uses. Only the first one: with a password set the API wants a sign-in, and what is
changed in the UI is left alone. Without a password it answers on IP addresses and local
names only, so this also is what lets it open on its domain"""

import shlex

from pyinfra.operations import python

from deploy.tasks.application import run
from deploy.tasks.application.quadlet import App
from deploy.tasks.common.facts import host_vars

PORT = 8749
# Runs in the container, which has deno but no python or curl. The password comes in on stdin,
# out of argv. The sign-in API answers without a session only while no password is set (401
# once there is one, and what is changed in the UI is left alone), and refuses a request that
# doesn't say where it came from, which is what the Origin is for
SET_PASSWORD = f"""
const base = "http://localhost:{PORT}/api/signin/v1/";
const password = (await new Response(Deno.stdin.readable).text()).trim();
const me = await fetch(base + "me");
if (me.status === 401) Deno.exit(0);
if (!me.ok) throw new Error("me: " + me.status);
if ((await me.json()).password) Deno.exit(0);
const set = await fetch(base + "me/password", {{
  method: "PUT",
  headers: {{ "Content-Type": "application/json", Origin: "http://localhost:{PORT}" }},
  body: JSON.stringify({{ next: password }}),
}});
if (!set.ok) throw new Error("set: " + set.status + " " + await set.text());
"""


def deploy(app: App):
    app.service()
    python.call(name=f"{app.name}: password", function=_set_password, app=app)


def _set_password(app: App):
    password = host_vars()["knightloader_password"]
    # The app answers once it is up, a little after its unit starts
    run.retry(
        lambda: run.run(
            f"podman exec -i {app.name}-web deno eval --allow-net=localhost:{PORT}"
            f" {shlex.quote(SET_PASSWORD)}",
            stdin=f"{password}\n",
            secret=True,
            sudo=app.become,
        ),
        retries=60,
    )
