package br.com.poison.estetica

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import java.io.BufferedReader
import java.io.InputStreamReader
import java.net.HttpURLConnection
import java.net.URL

object ApiClient {
    suspend fun get(route: String, token: String? = null): JSONObject = request("GET", route, null, token)

    suspend fun post(route: String, body: JSONObject, token: String? = null): JSONObject =
        request("POST", route, body, token)

    private suspend fun request(
        method: String,
        route: String,
        body: JSONObject?,
        token: String?
    ): JSONObject = withContext(Dispatchers.IO) {
        val connection = (URL("${AppConfig.API_BASE_URL}?route=$route").openConnection() as HttpURLConnection)
        try {
            connection.requestMethod = method
            connection.connectTimeout = 12_000
            connection.readTimeout = 15_000
            connection.setRequestProperty("Accept", "application/json")
            if (body != null) {
                connection.doOutput = true
                connection.setRequestProperty("Content-Type", "application/json; charset=utf-8")
                connection.outputStream.use { it.write(body.toString().toByteArray(Charsets.UTF_8)) }
            }
            if (!token.isNullOrBlank()) connection.setRequestProperty("Authorization", "Bearer $token")
            val code = connection.responseCode
            val stream = if (code in 200..299) connection.inputStream else connection.errorStream
            val response = BufferedReader(InputStreamReader(stream, Charsets.UTF_8)).use { it.readText() }
            val json = try { JSONObject(response) } catch (_: Exception) {
                JSONObject().put("ok", false).put("message", "Resposta inesperada do servidor (HTTP $code).")
            }
            if (code !in 200..299 && !json.has("message")) json.put("message", "Falha na comunicacao com o servidor (HTTP $code).")
            json
        } catch (e: Exception) {
            JSONObject().put("ok", false).put("message", "Nao foi possivel conectar a API. Confira o servidor e o endereco em AppConfig.kt.")
        } finally {
            connection.disconnect()
        }
    }
}

fun JSONObject.arrayOrEmpty(key: String): JSONArray = optJSONArray(key) ?: JSONArray()
