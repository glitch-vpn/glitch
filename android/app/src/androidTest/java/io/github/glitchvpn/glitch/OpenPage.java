// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch;

import android.util.Base64;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.InetSocketAddress;
import java.net.Proxy;
import java.net.URL;

/**
 * Prints {@link #OPENED} and the page at an address, or {@link #CLOSED} and why. Anything else is a
 * reader that failed. Started by app_process as the shell user: not every device has curl. In Java,
 * since the test APK leaves Kotlin's library to the app's. After the address may come the HTTP proxy
 * to ask, as `host:port`, and what it is told of who asks, as `login:password`.
 */
public final class OpenPage {
    // Both also in integration_test/support/another_program.dart.
    private static final String OPENED = "opened\n";
    private static final String CLOSED = "closed\n";

    private static final int PATIENCE_MS = 5000;

    public static void main(String[] arguments) throws IOException {
        HttpURLConnection connection =
                (HttpURLConnection) new URL(arguments[0]).openConnection(proxy(arguments));
        if (arguments.length > 2) {
            String login = Base64.encodeToString(arguments[2].getBytes(), Base64.NO_WRAP);
            connection.setRequestProperty("Proxy-Authorization", "Basic " + login);
        }
        connection.setConnectTimeout(PATIENCE_MS);
        connection.setReadTimeout(PATIENCE_MS);
        ByteArrayOutputStream page = new ByteArrayOutputStream();
        try (InputStream body = connection.getInputStream()) {
            byte[] chunk = new byte[8192];
            for (int read = body.read(chunk); read >= 0; read = body.read(chunk)) {
                page.write(chunk, 0, read);
            }
        } catch (IOException closed) {
            System.out.print(CLOSED + closed);
            System.out.flush();
            return;
        }
        System.out.print(OPENED);
        page.writeTo(System.out);
        System.out.flush();
    }

    private static Proxy proxy(String[] arguments) {
        if (arguments.length < 2) return Proxy.NO_PROXY;
        String[] address = arguments[1].split(":");
        return new Proxy(
                Proxy.Type.HTTP,
                new InetSocketAddress(address[0], Integer.parseInt(address[1])));
    }

    private OpenPage() {}
}
