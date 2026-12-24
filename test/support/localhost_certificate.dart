// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

/// A certificate for `localhost` made for these tests, which nothing trusts
/// unless a test does.
const localhostCertificate = '''
-----BEGIN CERTIFICATE-----
MIIBmjCCAUGgAwIBAgIUQOVJW04NoEXwYVQ1TwNQxSqcM+IwCgYIKoZIzj0EAwIw
FDESMBAGA1UEAwwJbG9jYWxob3N0MCAXDTI2MTEwNTIyMDAxOFoYDzIxMjYxMDEy
MjIwMDE4WjAUMRIwEAYDVQQDDAlsb2NhbGhvc3QwWTATBgcqhkjOPQIBBggqhkjO
PQMBBwNCAARkW6uU5utG2ix9NlqqpB/twXN44h92cazYO4PnQKQh3f3K6A3stcUc
Y8J0lSad8+7lUaw/jjmomL3/OvS7wviBo28wbTAdBgNVHQ4EFgQUvfOs7M1N/fuB
Wc8QIbXdPwRu0bgwHwYDVR0jBBgwFoAUvfOs7M1N/fuBWc8QIbXdPwRu0bgwDwYD
VR0TAQH/BAUwAwEB/zAaBgNVHREEEzARgglsb2NhbGhvc3SHBH8AAAEwCgYIKoZI
zj0EAwIDRwAwRAIgIBQ/xTc5v6Bp69IahNur0bMN5Rz2qVLHvYNeiMavHvkCICYo
lkjJJg6HdLhoXCi6U8e0PIKJkU4a7P/vbZ+g/tm5
-----END CERTIFICATE-----
''';

const _privateKey = '''
-----BEGIN PRIVATE KEY-----
MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQgq92eHuFCqpTzzU8D
5INSMXVNZN8dum1wu5jnVIz58cKhRANCAARkW6uU5utG2ix9NlqqpB/twXN44h92
cazYO4PnQKQh3f3K6A3stcUcY8J0lSad8+7lUaw/jjmomL3/OvS7wviB
-----END PRIVATE KEY-----
''';

/// What a server that shows [localhostCertificate] is bound with.
SecurityContext localhostServerContext() =>
    SecurityContext()
      ..useCertificateChainBytes(utf8.encode(localhostCertificate))
      ..usePrivateKeyBytes(utf8.encode(_privateKey));
