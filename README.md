# Using BroadcastChannels to do OAuth in popup

### The problem

You may want to do OAuth in a popup. This is very convenient both for the user, and for the
developer - the traditional OAuth flow relies on redirects, so either the user would lose their
state on the page, or the developer would have to implement some solution to keep the state
somewhere.

Unfortunately, doing so opens you to XS-Leaks. You can protect yourself - or rather the user, because
they're gonna be the affected party here - from such kinds of attacks by using the
`Cross-Origin-Opener-Policy`. Here you have two options:

1. `cross-origin-allow-popups` - this is less secure, and will break if the Identity Provider's page
   will send a stricter COOP header, for example `same-origin`.
2. `same-origin` - this is a stricter setting for the COOP header. This will break the relation
   between the opener window and the popup, so you will not be able to do a `postMessage` from the
   popup.

### The solution

There is a browser API, called Broadcast Channel API. It allows for same-origin communication
between browser contexts (windows, iframes, tabs, etc). Your popup window, which happens to have
access to it's own `winow.location` and thus also the OAuth code, is able to send that code over the
BroadcastChannel to your main window, assuming they have the same `origin`. This allows you to set
the COOP header to `same-origin` and still be able to have OAuth done via a popup window.

### GOTCHAs

Unfortunately, using the `same-origin` value for the header means the popup window handle you might
have will become useless - you won't be able to detect the popup window was closed.

### How to see it in action?

This repository provides a simple PoC to show the communication between the popup window and the
main window. It provides a simple `docker compose` configuration, that will spin up a NGINX
instance, serving two pages: `my-page` and `idp-service`. I used the browser Crypto API here, which
only works in secure (i.e. HTTPS) contexts, so running this example requires some setup.

First, make sure you have docker installed and configured. Next, make sure you have the `mkcert`
utility installed and you installed the CA using `mkcert -install`. From here, you can run the
`setup.bash` script, which will generate self-signed certificates for `my-page` and `idp-service`.
The final thing you need to do, which has not been scripted away, is adding two entries into your
`/etc/hosts` (or the equivalent for your system) and making sure the browser uses that file to
resolve the domain names (again, browser dependent).

The entries are as follows:

```
127.0.0.1 my-page
127.0.0.1 idp-service
```

After setting things up, you can run `docker compose up` to spin up the nginx server, and then you
can visit `https://my-page:8080` in your browser to play around with the concept.
