declare module 'node:crypto' {
  interface CipherStream {
    update(data: string | Uint8Array, inputEncoding?: 'utf8'): Uint8Array;
    final(): Uint8Array;
  }
  interface HmacStream {
    update(data: Uint8Array): HmacStream;
    digest(): Uint8Array;
  }
  const cryptoModule: {
    randomBytes(size: number): Uint8Array;
    pbkdf2Sync(
      password: string,
      salt: Uint8Array,
      iterations: number,
      keylen: number,
      digest: string,
    ): Uint8Array;
    createCipheriv(algorithm: string, key: Uint8Array, iv: Uint8Array): CipherStream;
    createDecipheriv(algorithm: string, key: Uint8Array, iv: Uint8Array): CipherStream;
    createHmac(algorithm: string, key: Uint8Array): HmacStream;
  };
  export default cryptoModule;
}
