package com.spyapp.crypto;

import android.util.Base64;
import java.nio.ByteBuffer;
import java.security.SecureRandom;
import javax.crypto.Cipher;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;

/**
 * AES-256-GCM encryption manager for end-to-end payload protection
 * Provides authenticated encryption with associated data (AEAD)
 */
public class CryptoManager {
    
    private static final String ALGORITHM = "AES/GCM/NoPadding";
    private static final int GCM_IV_LENGTH = 12; // 96 bits
    private static final int GCM_TAG_LENGTH = 128; // 128 bits
    
    // CRITICAL: This key MUST match the C2 server's key
    // In production, derive this from secure key exchange or embed obfuscated
    private static final String AES_KEY_BASE64 = "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8="; // 32 bytes = 256 bits
    
    private final SecretKeySpec secretKey;
    private final SecureRandom secureRandom;
    
    public CryptoManager() {
        byte[] keyBytes = Base64.decode(AES_KEY_BASE64, Base64.DEFAULT);
        this.secretKey = new SecretKeySpec(keyBytes, "AES");
        this.secureRandom = new SecureRandom();
    }
    
    /**
     * Encrypts plaintext data with AES-256-GCM
     * @param plaintext Raw data to encrypt
     * @return Base64-encoded ciphertext with prepended IV
     * Format: [12-byte IV][Ciphertext + Auth Tag]
     */
    public String encrypt(byte[] plaintext) throws Exception {
        // Generate random 12-byte IV
        byte[] iv = new byte[GCM_IV_LENGTH];
        secureRandom.nextBytes(iv);
        
        // Initialize cipher
        Cipher cipher = Cipher.getInstance(ALGORITHM);
        GCMParameterSpec gcmSpec = new GCMParameterSpec(GCM_TAG_LENGTH, iv);
        cipher.init(Cipher.ENCRYPT_MODE, secretKey, gcmSpec);
        
        // Encrypt and authenticate
        byte[] ciphertext = cipher.doFinal(plaintext);
        
        // Prepend IV to ciphertext: [IV][Ciphertext+Tag]
        ByteBuffer buffer = ByteBuffer.allocate(iv.length + ciphertext.length);
        buffer.put(iv);
        buffer.put(ciphertext);
        
        return Base64.encodeToString(buffer.array(), Base64.NO_WRAP);
    }
    
    /**
     * Encrypts plaintext string with AES-256-GCM
     * @param plaintext String data to encrypt
     * @return Base64-encoded ciphertext with prepended IV
     */
    public String encrypt(String plaintext) throws Exception {
        return encrypt(plaintext.getBytes("UTF-8"));
    }
    
    /**
     * Decrypts AES-256-GCM ciphertext
     * @param encryptedBase64 Base64-encoded [IV][Ciphertext+Tag]
     * @return Decrypted plaintext bytes
     */
    public byte[] decrypt(String encryptedBase64) throws Exception {
        byte[] encryptedData = Base64.decode(encryptedBase64, Base64.DEFAULT);
        
        // Extract IV and ciphertext
        ByteBuffer buffer = ByteBuffer.wrap(encryptedData);
        byte[] iv = new byte[GCM_IV_LENGTH];
        buffer.get(iv);
        
        byte[] ciphertext = new byte[buffer.remaining()];
        buffer.get(ciphertext);
        
        // Initialize cipher for decryption
        Cipher cipher = Cipher.getInstance(ALGORITHM);
        GCMParameterSpec gcmSpec = new GCMParameterSpec(GCM_TAG_LENGTH, iv);
        cipher.init(Cipher.DECRYPT_MODE, secretKey, gcmSpec);
        
        // Decrypt and verify authentication tag
        return cipher.doFinal(ciphertext);
    }
    
    /**
     * Decrypts AES-256-GCM ciphertext to string
     * @param encryptedBase64 Base64-encoded [IV][Ciphertext+Tag]
     * @return Decrypted plaintext string
     */
    public String decryptToString(String encryptedBase64) throws Exception {
        byte[] decrypted = decrypt(encryptedBase64);
        return new String(decrypted, "UTF-8");
    }
}
