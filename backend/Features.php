<?php

    class features {
        public $key = 'PpNQF5QwkUX8YZYb';
        public $iv = 'FwV2Is4IHqWQsWEs';
        
        public function encryptText($text, $key, $iv) {
            $cipher = "AES-128-CBC";
            $options = OPENSSL_RAW_DATA;
            $encrypted = openssl_encrypt($text, $cipher, $key, $options, $iv);
            return bin2hex($encrypted);
        }
        
        public function decryptText($encryptedText, $key, $iv) {
            $cipher = "AES-128-CBC";
            $options = OPENSSL_RAW_DATA;
            $decrypted = openssl_decrypt(hex2bin($encryptedText), $cipher, $key, $options, $iv);
            return $decrypted;
        }

        public function isJson($string) {
            return ((is_string($string) &&
                    (is_object(json_decode($string)) ||
                    is_array(json_decode($string))))) ? true : false;
        }

        public function generateRandomString($length) {
            $characters = 'abcdefghijklmnopqrstuvwxyz0123456789';
            $randomString = '';
            $charactersLength = strlen($characters);
        
            for ($i = 0; $i < $length; $i++) {
                $randomString .= $characters[rand(0, $charactersLength - 1)];
            }
        
            return $randomString;
        }
    }

    $featuresClass = new features();

?>