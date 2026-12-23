# Scripts served with the web app

Copied unchanged from the official npm packages, so the app does not run code
from other servers and does not wait for them.

| File | Package | Licence | Loaded by |
|---|---|---|---|
| `ably.min-2.30.0.js` | `ably@2.30.0`, `build/ably.min.js` | Apache 2.0 | the chat connection, on first use (`script_loader.dart`) |
| `lame.min-1.2.1.js` | `lamejs@1.2.1`, `lame.min.js` | LGPL 3.0, based on [LAME](https://lame.sourceforge.net) | `egyakin_voice_encode.js`, for the first voice note |

To update one, add the new file with its version in the name (browsers keep
`.js` files for days) and change the name where it is loaded.
