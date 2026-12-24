// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch;

import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;

/**
 * Prints the page at an address, started by app_process as the shell user: not every device has
 * curl. In Java, since the test APK leaves Kotlin's library to the app's.
 */
public final class OpenPage {
    private static final int PATIENCE_MS = 5000;

    public static void main(String[] arguments) throws IOException {
        HttpURLConnection connection =
                (HttpURLConnection) new URL(arguments[0]).openConnection();
        connection.setConnectTimeout(PATIENCE_MS);
        connection.setReadTimeout(PATIENCE_MS);
        try (InputStream page = connection.getInputStream()) {
            byte[] chunk = new byte[8192];
            for (int read = page.read(chunk); read >= 0; read = page.read(chunk)) {
                System.out.write(chunk, 0, read);
            }
        } catch (IOException closed) {
            System.exit(1);
        }
        System.out.flush();
    }

    private OpenPage() {}
}
