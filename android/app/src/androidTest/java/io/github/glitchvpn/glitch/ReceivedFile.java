// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;

/**
 * An app that a file can be shared with: it keeps the file where the shell user reads it
 * (receivedFile of integration_test/share_and_save_test.dart). In Java, as {@link OpenPage} is.
 */
public final class ReceivedFile extends Activity {
    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        File kept = new File(getExternalFilesDir(null), "received.txt");
        File coming = new File(getExternalFilesDir(null), "coming.txt");
        try (InputStream file =
                getContentResolver()
                        .openInputStream(getIntent().getParcelableExtra(Intent.EXTRA_STREAM))) {
            Files.copy(file, coming.toPath(), StandardCopyOption.REPLACE_EXISTING);
            Files.move(coming.toPath(), kept.toPath(), StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException unread) {
            throw new IllegalStateException(unread);
        }
        finish();
    }
}
