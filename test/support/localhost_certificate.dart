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
    _serverContext(localhostCertificate, _privateKey);

/// [localhostCertificate]'s like for `provider.test`, a name that is not on the
/// user's own network.
const providerCertificate = '''
-----BEGIN CERTIFICATE-----
MIIBoTCCAUegAwIBAgIUeHvU5TH9OR8Vql6NuY1zhxYjdq0wCgYIKoZIzj0EAwIw
GDEWMBQGA1UEAwwNcHJvdmlkZXIudGVzdDAgFw0yNjEyMjUwNjM2MDdaGA8yMTI2
MTIwMTA2MzYwN1owGDEWMBQGA1UEAwwNcHJvdmlkZXIudGVzdDBZMBMGByqGSM49
AgEGCCqGSM49AwEHA0IABJZ28hg0eBzRxO7W3gwfa3IQaEADrH7x3nXWr9mqmXY/
cdgIIQ1Gsj5qHDNewMksJuYQiM6/0NzuDXemu57Qv/ijbTBrMB0GA1UdDgQWBBRL
HpOYTphdFMVvVUBD/ReV3OXigjAfBgNVHSMEGDAWgBRLHpOYTphdFMVvVUBD/ReV
3OXigjAPBgNVHRMBAf8EBTADAQH/MBgGA1UdEQQRMA+CDXByb3ZpZGVyLnRlc3Qw
CgYIKoZIzj0EAwIDSAAwRQIhAOxO41F+LH9/JcqkFQYlge+9zAMn9xNVfesH05sp
yfhdAiAudj7yh3aVqMncnJG9/LaiVp77kt3FB7qiU1jVAkyVOQ==
-----END CERTIFICATE-----
''';

const _providerPrivateKey = '''
-----BEGIN PRIVATE KEY-----
MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQgbUnMi3mpe02g8b3/
KpKL3cr2sHTBmZo/AaTM6tq78EahRANCAASWdvIYNHgc0cTu1t4MH2tyEGhAA6x+
8d511q/Zqpl2P3HYCCENRrI+ahwzXsDJLCbmEIjOv9Dc7g13prue0L/4
-----END PRIVATE KEY-----
''';

/// What a server that shows [providerCertificate] is bound with.
SecurityContext providerServerContext() =>
    _serverContext(providerCertificate, _providerPrivateKey);

SecurityContext _serverContext(String certificate, String privateKey) =>
    SecurityContext()
      ..useCertificateChainBytes(utf8.encode(certificate))
      ..usePrivateKeyBytes(utf8.encode(privateKey));
