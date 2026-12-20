import std;
import crypto_ecdsa from "..";
fn main() {
    let pub = "\x04\x60\xfe\xd4\xba\x25\x5a\x9d\x31\xc9\x61\xeb\x74\xc6\x35\x6d\x68\xc0\x49\xb8\x92\x3b\x61\xfa\x6c\xe6\x69\x62\x2e\x60\xf2\x9f\xb6\x79\x03\xfe\x10\x08\xb8\xbc\x99\xa4\x1a\xe9\xe9\x56\x28\xbc\x64\xf2\xf1\xb2\x0c\x2d\x7e\x9f\x51\x77\xa3\xc2\x94\xd4\x46\x22\x99"; let raw = "\xef\xd4\x8b\x2a\xac\xb6\xa8\xfd\x11\x40\xdd\x9c\xd4\x5e\x81\xd6\x9d\x2c\x87\x7b\x56\xaa\xf9\x91\xc3\x4d\x0e\xa8\x4e\xaf\x37\x16\xf7\xcb\x1c\x94\x2d\x65\x7c\x41\xd4\x36\xc7\xa1\xb6\xe2\x9f\x65\xf3\xe9\x00\xdb\xb9\xaf\xf4\x06\x4d\xc4\xab\x2f\x84\x3a\xcd\xa8"; let der = "\x30\x46\x02\x21\x00\xef\xd4\x8b\x2a\xac\xb6\xa8\xfd\x11\x40\xdd\x9c\xd4\x5e\x81\xd6\x9d\x2c\x87\x7b\x56\xaa\xf9\x91\xc3\x4d\x0e\xa8\x4e\xaf\x37\x16\x02\x21\x00\xf7\xcb\x1c\x94\x2d\x65\x7c\x41\xd4\x36\xc7\xa1\xb6\xe2\x9f\x65\xf3\xe9\x00\xdb\xb9\xaf\xf4\x06\x4d\xc4\xab\x2f\x84\x3a\xcd\xa8"; var key = crypto_ecdsa::PublicKey { .. };
    assert(crypto_ecdsa::init(key, pub) == 0);
    assert(crypto_ecdsa::verify_ecdsa(key, "ES256", "sample", raw) == 0);
    assert(crypto_ecdsa::verify_ecdsa(key, "ECDSA-P256-SHA256-DER", "sample", der) == 0);
    var bad = str(pub); bad[64] ^= 1; assert(crypto_ecdsa::init(key, bad) == 1);
    assert(crypto_ecdsa::ecdsa_diagnostic(crypto_ecdsa::verify_ecdsa(key, "ES256", "Sample", raw)) == "signature mismatch");
    for i in der.len { assert(crypto_ecdsa::verify_ecdsa(key, "ECDSA-P256-SHA256-DER", "sample", der[0..i]) == 3); }
    assert(crypto_ecdsa::verify_ecdsa(key, "ES256", "sample", raw) == 0);
    crypto_ecdsa::release(key); assert(crypto_ecdsa::verify_ecdsa(key, "ES256", "sample", raw) == 1); // Public RFC 6979 Appendix A.2.5 test key.
    let scalar = "\xc9\xaf\xa9\xd8\x45\xba\x75\x16\x6b\x5c\x21\x57\x67\xb1\xd6\x93\x4e\x50\xc3\xdb\x36\xe8\x9b\x12\x7b\x8a\x62\x2b\x12\x0f\x67\x21";
    let other = "\x30\x45\x02\x21\x00\xf1\xab\xb0\x23\x51\x83\x51\xcd\x71\xd8\x81\x56\x7b\x1e\xa6\x63\xed\x3e\xfc\xf6\xc5\x13\x2b\x35\x4f\x28\xd3\xb0\xb7\xd3\x83\x67\x02\x20\x01\x9f\x41\x13\x74\x2a\x2b\x14\xbd\x25\x92\x6b\x49\xc6\x49\x15\x5f\x26\x7e\x60\xd3\x81\x4b\x4c\x0c\xc8\x42\x50\xe4\x6f\x00\x83";
    var signed = str("");
    assert(crypto_ecdsa::sign_p256(scalar, pub, "sample", signed) && signed[..] == der);
    signed.clear();
    assert(crypto_ecdsa::sign_p256(scalar, pub, "test", signed) && signed[..] == other);
    assert(!crypto_ecdsa::sign_p256(scalar, bad, "test", signed) && signed[..] == other);
    var sec: u8[121] = [0; 121];
    assert(crypto_ecdsa::encode_sec1(scalar, sec) && sec[56..] == pub);
    assert(crypto_ecdsa::generate_sec1(sec));
    signed.clear();
    assert(crypto_ecdsa::sign_p256(sec[7..39], sec[56..], "key proof", signed));
    assert(crypto_ecdsa::init(key, sec[56..]) == 0);
    assert(crypto_ecdsa::verify_ecdsa(key, "ECDSA-P256-SHA256-DER", "key proof", signed) == 0);
    assert(crypto_ecdsa::verify_ecdsa(key, "RS256", "key proof", signed) == 2);
    var long_msg = str(""); for i in 120 { long_msg.push((65 + i % 26) as u8); }
    signed.clear();
    assert(crypto_ecdsa::sign_p256(scalar, pub, long_msg, signed));
    assert(crypto_ecdsa::init(key, pub) == 0 && crypto_ecdsa::verify_ecdsa(key, "ECDSA-P256-SHA256-DER", long_msg, signed) == 0);
    signed.clear();
    assert(crypto_ecdsa::sign_p256_drbg(scalar, pub, "sample", 1, signed));
    assert(crypto_ecdsa::verify_ecdsa(key, "ECDSA-P256-SHA256-DER", "sample", signed) == 0);
    assert(!crypto_ecdsa::sign_p256_drbg(scalar, pub, "sample", 16, signed));
    assert(!crypto_ecdsa::generate_sec1_tries(sec, 0));
    assert(crypto_ecdsa::ecdsa_diagnostic(0) == "ok" && crypto_ecdsa::ecdsa_diagnostic(2) == "unsupported algorithm");
    print("E2E OK");
}
