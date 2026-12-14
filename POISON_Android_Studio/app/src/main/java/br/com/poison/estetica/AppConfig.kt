package br.com.poison.estetica

/**
 * Endereco do PHP API. No emulador Android, 10.0.2.2 aponta para o computador.
 * Em celular fisico, troque pelo IP local do computador na mesma rede Wi-Fi.
 * Exemplo: http://192.168.0.15/poison_api/index.php
 */
object AppConfig {
    const val API_BASE_URL = "http://10.0.2.2:8080/poison_api/index.php"
    const val WHATSAPP_NUMBER = "5527999291037"
}
