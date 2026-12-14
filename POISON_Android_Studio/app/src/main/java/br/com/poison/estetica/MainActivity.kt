package br.com.poison.estetica

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject
import java.text.NumberFormat
import java.util.Locale

private val PoisonBlack = Color(0xFF090A0C)
private val PoisonPanel = Color(0xFF17191D)
private val PoisonRed = Color(0xFFE11D2E)
private val PoisonWhite = Color(0xFFF5F5F5)
private val PoisonGray = Color(0xFFA8ABB2)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { PoisonApp() }
    }
}

@Composable
private fun PoisonApp() {
    val context = LocalContext.current
    val prefs = remember { context.getSharedPreferences("poison", 0) }
    val scope = rememberCoroutineScope()
    var screen by remember { mutableStateOf("Inicio") }
    var services by remember { mutableStateOf(emptyList<JSONObject>()) }
    var products by remember { mutableStateOf(emptyList<JSONObject>()) }
    var combos by remember { mutableStateOf(emptyList<JSONObject>()) }
    var promotions by remember { mutableStateOf(emptyList<JSONObject>()) }
    var adminToken by remember { mutableStateOf(prefs.getString("admin_token", "") ?: "") }
    var notice by remember { mutableStateOf("") }
    var busy by remember { mutableStateOf(false) }

    fun loadCatalog() {
        scope.launch {
            busy = true
            val serviceResult = ApiClient.get("services")
            val productResult = ApiClient.get("products")
            val offersResult = ApiClient.get("offers")
            if (serviceResult.optBoolean("ok")) services = serviceResult.arrayOrEmpty("data").toListJson()
            if (productResult.optBoolean("ok")) products = productResult.arrayOrEmpty("data").toListJson()
            if (offersResult.optBoolean("ok")) { combos = offersResult.arrayOrEmpty("combos").toListJson(); promotions = offersResult.arrayOrEmpty("promocoes").toListJson() }
            val errors = mutableListOf<String>()
            if (!serviceResult.optBoolean("ok")) errors.add("Servicos: ${serviceResult.optString("message", "falha na API")}")
            if (!productResult.optBoolean("ok")) errors.add("Loja: ${productResult.optString("message", "falha na API")}")
            if (errors.isNotEmpty()) {
                notice = errors.joinToString(" | ")
            } else if (services.isEmpty() && products.isEmpty()) {
                notice = "API conectada, mas o banco nao tem servicos ativos nem produtos com estoque. Importe sql/catalogo_android_migration.sql e confira os servicos cadastrados."
            } else {
                notice = ""
            }
            busy = false
        }
    }

    LaunchedEffect(Unit) { loadCatalog() }

    MaterialTheme(
        colorScheme = darkColorScheme(
            primary = PoisonRed,
            onPrimary = Color.White,
            background = PoisonBlack,
            surface = PoisonPanel,
            onSurface = PoisonWhite,
            onBackground = PoisonWhite,
            secondary = PoisonGray
        )
    ) {
        Scaffold(
            containerColor = PoisonBlack,
            topBar = {
                Column(Modifier.fillMaxWidth().background(PoisonBlack)) {
                    Row(
                        Modifier.fillMaxWidth().padding(horizontal = 18.dp, vertical = 12.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Image(
                            painter = painterResource(R.drawable.logo_poison),
                            contentDescription = "Logo POISON",
                            modifier = Modifier.size(width = 88.dp, height = 48.dp),
                            contentScale = ContentScale.Fit
                        )
                        Spacer(Modifier.weight(1f))
                        Text("ESTÉTICA AUTOMOTIVA", color = PoisonGray, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                    }
                    Box(Modifier.fillMaxWidth().height(2.dp).background(PoisonRed))
                }
            },
            bottomBar = {
                NavigationBar(containerColor = Color(0xFF121316), contentColor = PoisonWhite) {
                    val destinations = listOf("Inicio", "Servicos", "Agendar", "Orcamento", "Loja")
                    val icons = listOf(Icons.Default.Home, Icons.Default.DirectionsCar, Icons.Default.CalendarMonth, Icons.Default.RequestQuote, Icons.Default.ShoppingBag)
                    destinations.forEachIndexed { index, label ->
                        NavigationBarItem(
                            selected = screen == label,
                            onClick = { screen = label; notice = ""; if (label == "Servicos" || label == "Loja") loadCatalog() },
                            icon = { Icon(icons[index], contentDescription = label) },
                            label = { Text(if (label == "Orcamento") "Orçar" else label, fontSize = 10.sp) },
                            colors = NavigationBarItemDefaults.colors(
                                selectedIconColor = PoisonRed,
                                selectedTextColor = PoisonRed,
                                indicatorColor = Color(0xFF32151A),
                                unselectedIconColor = PoisonGray,
                                unselectedTextColor = PoisonGray
                            )
                        )
                    }
                }
            }
        ) { padding ->
            Column(Modifier.fillMaxSize().padding(padding)) {
                if (notice.isNotBlank()) {
                    Row(
                        Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp)
                            .background(Color(0xFF2C171B), RoundedCornerShape(10.dp)).padding(12.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(notice, color = PoisonWhite, modifier = Modifier.weight(1f), fontSize = 13.sp)
                        IconButton(onClick = { notice = "" }) { Icon(Icons.Default.Close, null, tint = PoisonGray) }
                    }
                }
                when (screen) {
                    "Inicio" -> HomeScreen(
                        onServices = { screen = "Servicos" },
                        onBooking = { screen = "Agendar" },
                        onQuote = { screen = "Orcamento" },
                        onAdmin = { screen = "Admin" },
                        onHistory = { screen = "Historico" },
                        onWhatsApp = { openWhatsApp(context) }
                    )
                    "Servicos" -> ServicesScreen(services, combos, promotions, busy, onRefresh = { loadCatalog() })
                    "Historico" -> HistoryScreen()
                    "Agendar" -> BookingScreen(services, onSubmit = { payload ->
                        scope.launch {
                            busy = true
                            val result = ApiClient.post("appointment", payload)
                            notice = result.optString("message", "Nao foi possivel registrar o agendamento.")
                            if (result.optBoolean("ok")) screen = "Inicio"
                            busy = false
                        }
                    }, busy = busy)
                    "Orcamento" -> QuoteScreen(services, onSubmit = { payload ->
                        scope.launch {
                            busy = true
                            val result = ApiClient.post("quote", payload)
                            notice = result.optString("message", "Nao foi possivel enviar o orcamento.")
                            if (result.optBoolean("ok")) screen = "Inicio"
                            busy = false
                        }
                    }, busy = busy)
                    "Loja" -> ProductsScreen(products, busy, onRefresh = { loadCatalog() }, onOrder = { payload ->
                        scope.launch {
                            busy = true
                            val result = ApiClient.post("order", payload)
                            notice = result.optString("message", "Nao foi possivel registrar o pedido.")
                            busy = false
                        }
                    }, busy = busy)
                    "Admin" -> AdminScreen(
                        token = adminToken,
                        onLogin = { user, password ->
                            scope.launch {
                                busy = true
                                val result = ApiClient.post("admin_login", JSONObject().put("usuario", user).put("senha", password))
                                if (result.optBoolean("ok")) {
                                    adminToken = result.optString("token")
                                    prefs.edit().putString("admin_token", adminToken).apply()
                                    notice = "Acesso administrativo liberado."
                                } else notice = result.optString("message", "Falha no login.")
                                busy = false
                            }
                        },
                        onLogout = {
                            val oldToken = adminToken
                            scope.launch { ApiClient.post("admin_logout", JSONObject(), oldToken) }
                            adminToken = ""
                            prefs.edit().remove("admin_token").apply()
                            notice = "Voce saiu do painel administrativo."
                        },
                        onMessage = { notice = it },
                        busy = busy
                    )
                }
            }
        }
    }
}

@Composable
private fun HomeScreen(
    onServices: () -> Unit,
    onBooking: () -> Unit,
    onQuote: () -> Unit,
    onAdmin: () -> Unit,
    onHistory: () -> Unit,
    onWhatsApp: () -> Unit
) {
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp)) {
        Text("DETAIL STUDIO • ESTÉTICA AUTOMOTIVA", color = PoisonRed, fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.4.sp)
        Spacer(Modifier.height(8.dp))
        Text("SEU CARRO.\nNOSSO PADRÃO.", color = PoisonWhite, fontSize = 34.sp, lineHeight = 37.sp, fontWeight = FontWeight.Black)
        Text("Muito mais que limpeza. Cuidado minucioso para renovar, corrigir e proteger cada detalhe do seu veículo.", color = PoisonGray, fontSize = 14.sp, lineHeight = 21.sp, modifier = Modifier.padding(top = 12.dp, bottom = 18.dp))
        Image(
            painter = painterResource(R.drawable.civic),
            contentDescription = "Veiculo da campanha POISON",
            modifier = Modifier.fillMaxWidth().height(190.dp),
            contentScale = ContentScale.Crop
        )
        Spacer(Modifier.height(18.dp))
        Button(onClick = onBooking, modifier = Modifier.fillMaxWidth(), colors = ButtonDefaults.buttonColors(containerColor = PoisonRed), shape = RoundedCornerShape(10.dp)) {
            Icon(Icons.Default.CalendarMonth, null); Spacer(Modifier.width(8.dp)); Text("AGENDAR MEU HORÁRIO", fontWeight = FontWeight.Bold)
        }
        OutlinedButton(onClick = onServices, modifier = Modifier.fillMaxWidth(), border = BorderStroke(1.dp, PoisonRed), colors = ButtonDefaults.outlinedButtonColors(contentColor = PoisonWhite), shape = RoundedCornerShape(10.dp)) {
            Text("EXPLORAR SERVIÇOS")
        }
        Row(Modifier.fillMaxWidth().padding(top = 16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            FeatureChip("DETALHAMENTO")
            FeatureChip("PROTEÇÃO")
            FeatureChip("ACABAMENTO")
        }
        Spacer(Modifier.height(22.dp))
        Text("CUIDADO QUE APARECE.", color = PoisonWhite, fontSize = 20.sp, fontWeight = FontWeight.Bold)
        Text("Lavagem, higienização, polimento, vitrificação, insulfilm, PPF e muito mais.", color = PoisonGray, modifier = Modifier.padding(top = 6.dp, bottom = 14.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            ActionTile("Solicitar orçamento", Icons.Default.RequestQuote, onQuote, Modifier.weight(1f))
            ActionTile("Falar no WhatsApp", Icons.Default.Chat, onWhatsApp, Modifier.weight(1f))
        }
        Spacer(Modifier.height(12.dp))
        OutlinedButton(onClick = onHistory, modifier = Modifier.fillMaxWidth(), border = BorderStroke(1.dp, Color(0xFF55585F)), colors = ButtonDefaults.outlinedButtonColors(contentColor = PoisonGray)) {
            Icon(Icons.Default.History, null); Spacer(Modifier.width(8.dp)); Text("CONSULTAR HISTÓRICO PELA PLACA")
        }
        OutlinedButton(onClick = onAdmin, modifier = Modifier.fillMaxWidth(), border = BorderStroke(1.dp, Color(0xFF55585F)), colors = ButtonDefaults.outlinedButtonColors(contentColor = PoisonGray)) {
            Icon(Icons.Default.AdminPanelSettings, null); Spacer(Modifier.width(8.dp)); Text("ÁREA ADMINISTRATIVA")
        }
        Text("POISON • Estética Automotiva", color = PoisonGray, fontSize = 11.sp, modifier = Modifier.align(Alignment.CenterHorizontally).padding(vertical = 20.dp))
    }
}

@Composable
private fun FeatureChip(text: String) {
    Box(Modifier.background(PoisonPanel, RoundedCornerShape(8.dp)).padding(horizontal = 9.dp, vertical = 8.dp)) {
        Text(text, color = PoisonGray, fontSize = 9.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
private fun ActionTile(title: String, icon: androidx.compose.ui.graphics.vector.ImageVector, onClick: () -> Unit, modifier: Modifier = Modifier) {
    Card(onClick = onClick, modifier = modifier, colors = CardDefaults.cardColors(containerColor = PoisonPanel), shape = RoundedCornerShape(12.dp)) {
        Column(Modifier.padding(14.dp)) {
            Icon(icon, null, tint = PoisonRed)
            Spacer(Modifier.height(9.dp))
            Text(title, color = PoisonWhite, fontWeight = FontWeight.SemiBold, fontSize = 13.sp)
        }
    }
}

@Composable
private fun ServicesScreen(services: List<JSONObject>, combos: List<JSONObject>, promotions: List<JSONObject>, busy: Boolean, onRefresh: () -> Unit) {
    Column(Modifier.fillMaxSize().padding(horizontal = 16.dp)) {
        ScreenHeading("NOSSOS SERVIÇOS", "Escolha os cuidados para o seu veículo.", onRefresh)
        if (busy) LinearProgressIndicator(Modifier.fillMaxWidth(), color = PoisonRed)
        if (services.isEmpty()) EmptyState("Nenhum serviço carregado", "Confira se a API POISON está instalada e conectada ao banco.")
        else LazyColumn(contentPadding = PaddingValues(bottom = 24.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            item { if (promotions.isNotEmpty() || combos.isNotEmpty()) {
                Text("COMBOS E OFERTAS", color = PoisonRed, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 4.dp))
                combos.forEach { offer -> Card(colors = CardDefaults.cardColors(containerColor = Color(0xFF29161A)), modifier = Modifier.fillMaxWidth().padding(top = 6.dp)) { Column(Modifier.padding(12.dp)) { Text(offer.optString("nome"), color = PoisonWhite, fontWeight = FontWeight.Bold); Text(offer.optString("descricao"), color = PoisonGray, fontSize = 12.sp); Text(money(offer.optString("preco_combo")), color = PoisonRed, fontWeight = FontWeight.Bold) } } }
                promotions.forEach { offer -> Card(colors = CardDefaults.cardColors(containerColor = Color(0xFF29161A)), modifier = Modifier.fillMaxWidth().padding(top = 6.dp)) { Column(Modifier.padding(12.dp)) { Text(offer.optString("nome"), color = PoisonWhite, fontWeight = FontWeight.Bold); Text(offer.optString("descricao"), color = PoisonGray, fontSize = 12.sp); Text("Oferta válida até ${offer.optString("data_fim")}", color = PoisonRed, fontSize = 11.sp) } } }
            } }
            items(services, key = { it.optInt("id_servico") }) { service ->
                Card(colors = CardDefaults.cardColors(containerColor = PoisonPanel), shape = RoundedCornerShape(12.dp)) {
                    Column(Modifier.fillMaxWidth().padding(15.dp)) {
                        Text(service.optString("categoria", "ESTÉTICA AUTOMOTIVA").uppercase(), color = PoisonRed, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                        Text(service.optString("nome"), color = PoisonWhite, fontSize = 17.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 4.dp))
                        Text(service.optString("descricao"), color = PoisonGray, fontSize = 13.sp, modifier = Modifier.padding(top = 5.dp))
                        Row(Modifier.fillMaxWidth().padding(top = 10.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text("${service.optInt("duracao_minutos")} min", color = PoisonGray, fontSize = 12.sp)
                            Spacer(Modifier.weight(1f))
                            Text("A partir de ${money(service.optString("valor_base"))}", color = PoisonWhite, fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun HistoryScreen() {
    val scope = rememberCoroutineScope()
    var plate by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var loading by remember { mutableStateOf(false) }
    var message by remember { mutableStateOf("") }
    var records by remember { mutableStateOf(emptyList<JSONObject>()) }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp)) {
        ScreenHeading("HISTÓRICO DO VEÍCULO", "Consulte os atendimentos usando a placa e o telefone informado no cadastro.")
        FormField("Placa do veículo", plate, { plate = it.uppercase() })
        FormField("Telefone cadastrado", phone, { phone = it })
        Button(onClick = {
            scope.launch {
                loading = true; message = ""
                val result = ApiClient.post("history", JSONObject().put("placa", plate).put("telefone", phone))
                if (result.optBoolean("ok")) { records = result.arrayOrEmpty("data").toListJson(); if (records.isEmpty()) message = "Nenhum atendimento encontrado para esses dados." }
                else message = result.optString("message", "Não foi possível consultar o histórico.")
                loading = false
            }
        }, enabled = !loading, modifier = Modifier.fillMaxWidth().padding(top = 8.dp), colors = ButtonDefaults.buttonColors(containerColor = PoisonRed)) {
            if (loading) CircularProgressIndicator(Modifier.size(18.dp), color = Color.White) else Text("CONSULTAR HISTÓRICO")
        }
        if (message.isNotBlank()) Text(message, color = PoisonGray, fontSize = 13.sp, modifier = Modifier.padding(top = 14.dp))
        records.forEach { item ->
            Card(colors = CardDefaults.cardColors(containerColor = PoisonPanel), modifier = Modifier.fillMaxWidth().padding(top = 10.dp)) {
                Column(Modifier.padding(14.dp)) {
                    Text("Atendimento #${item.optInt("id_agendamento")}", color = PoisonRed, fontWeight = FontWeight.Bold)
                    Text(item.optString("servicos", "Serviços não informados"), color = PoisonWhite, fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(top = 5.dp))
                    Text("Data: ${item.optString("data_hora_inicio")} • Status: ${item.optString("status")}", color = PoisonGray, fontSize = 12.sp)
                    Text("Total: ${money(item.optString("total_servicos"))}", color = PoisonWhite, modifier = Modifier.padding(top = 5.dp))
                }
            }
        }
    }
}

@Composable
private fun BookingScreen(services: List<JSONObject>, onSubmit: (JSONObject) -> Unit, busy: Boolean) {
    var name by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var plate by remember { mutableStateOf("") }
    var brand by remember { mutableStateOf("") }
    var model by remember { mutableStateOf("") }
    var date by remember { mutableStateOf("") }
    var time by remember { mutableStateOf("") }
    var notes by remember { mutableStateOf("") }
    val selected = remember { mutableStateListOf<Int>() }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp)) {
        ScreenHeading("AGENDAMENTO", "Envie sua solicitação. A equipe confirmará o horário.")
        FormField("Nome completo", name, { name = it })
        FormField("Telefone / WhatsApp", phone, { phone = it })
        FormField("E-mail (opcional)", email, { email = it })
        Text("SEU VEÍCULO", color = PoisonRed, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 12.dp, bottom = 4.dp))
        FormField("Placa (ex.: ABC1D23)", plate, { plate = it.uppercase() })
        FormField("Marca", brand, { brand = it })
        FormField("Modelo", model, { model = it })
        Text("SERVIÇOS DESEJADOS", color = PoisonRed, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 12.dp, bottom = 4.dp))
        if (services.isEmpty()) Text("Os serviços serão carregados quando a API estiver conectada.", color = PoisonGray, fontSize = 12.sp)
        services.forEach { service ->
            val id = service.optInt("id_servico")
            Row(Modifier.fillMaxWidth().padding(vertical = 3.dp), verticalAlignment = Alignment.CenterVertically) {
                Checkbox(checked = selected.contains(id), onCheckedChange = { checked -> if (checked) selected.add(id) else selected.remove(id) }, colors = CheckboxDefaults.colors(checkedColor = PoisonRed))
                Text(service.optString("nome"), color = PoisonWhite, modifier = Modifier.weight(1f), fontSize = 13.sp)
                Text(money(service.optString("valor_base")), color = PoisonGray, fontSize = 12.sp)
            }
        }
        Text("DATA E HORÁRIO", color = PoisonRed, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 12.dp, bottom = 4.dp))
        FormField("Data (AAAA-MM-DD)", date, { date = it })
        FormField("Horário (HH:MM)", time, { time = it })
        FormField("Observações (opcional)", notes, { notes = it }, singleLine = false)
        Button(
            onClick = { onSubmit(JSONObject().put("nome", name).put("telefone", phone).put("email", email).put("placa", plate).put("marca", brand).put("modelo", model).put("data", date).put("hora", time).put("observacoes", notes).put("servicos", selected.toJsonArray())) },
            enabled = !busy && services.isNotEmpty(), modifier = Modifier.fillMaxWidth().padding(top = 12.dp, bottom = 28.dp),
            colors = ButtonDefaults.buttonColors(containerColor = PoisonRed), shape = RoundedCornerShape(10.dp)
        ) { if (busy) CircularProgressIndicator(Modifier.size(18.dp), color = Color.White) else Text("ENVIAR AGENDAMENTO", fontWeight = FontWeight.Bold) }
    }
}

@Composable
private fun QuoteScreen(services: List<JSONObject>, onSubmit: (JSONObject) -> Unit, busy: Boolean) {
    var name by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var brand by remember { mutableStateOf("") }
    var model by remember { mutableStateOf("") }
    var plate by remember { mutableStateOf("") }
    var description by remember { mutableStateOf("") }
    val selected = remember { mutableStateListOf<Int>() }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp)) {
        ScreenHeading("SOLICITAR ORÇAMENTO", "Conte o que deseja fazer no seu carro.")
        FormField("Nome completo", name, { name = it })
        FormField("Telefone / WhatsApp", phone, { phone = it })
        FormField("E-mail (opcional)", email, { email = it })
        FormField("Marca do veículo (opcional)", brand, { brand = it })
        FormField("Modelo (opcional)", model, { model = it })
        FormField("Placa (opcional)", plate, { plate = it.uppercase() })
        Text("SERVIÇOS DE INTERESSE", color = PoisonRed, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 12.dp, bottom = 4.dp))
        services.forEach { service ->
            val id = service.optInt("id_servico")
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Checkbox(checked = selected.contains(id), onCheckedChange = { checked -> if (checked) selected.add(id) else selected.remove(id) }, colors = CheckboxDefaults.colors(checkedColor = PoisonRed))
                Text(service.optString("nome"), color = PoisonWhite, fontSize = 13.sp)
            }
        }
        FormField("Descreva o que precisa", description, { description = it }, singleLine = false)
        Button(onClick = { onSubmit(JSONObject().put("nome", name).put("telefone", phone).put("email", email).put("marca", brand).put("modelo", model).put("placa", plate).put("descricao", description).put("servicos", selected.toJsonArray())) }, enabled = !busy, modifier = Modifier.fillMaxWidth().padding(top = 12.dp, bottom = 28.dp), colors = ButtonDefaults.buttonColors(containerColor = PoisonRed), shape = RoundedCornerShape(10.dp)) {
            if (busy) CircularProgressIndicator(Modifier.size(18.dp), color = Color.White) else Text("ENVIAR PEDIDO DE ORÇAMENTO", fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
private fun ProductsScreen(products: List<JSONObject>, busy: Boolean, onRefresh: () -> Unit, onOrder: (JSONObject) -> Unit) {
    Column(Modifier.fillMaxSize().padding(horizontal = 16.dp)) {
        ScreenHeading("LOJA POISON", "Produtos e cheirinhos personalizados.", onRefresh)
        if (busy) LinearProgressIndicator(Modifier.fillMaxWidth(), color = PoisonRed)
        if (products.isEmpty()) EmptyState("Nenhum produto disponível", "Importe sql/catalogo_android_migration.sql e toque em atualizar.")
        else LazyColumn(contentPadding = PaddingValues(bottom = 24.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            items(products, key = { it.optInt("id_produto") }) { product ->
                ProductCard(product, busy, onOrder)
            }
        }
    }
}

@Composable
private fun ProductCard(product: JSONObject, busy: Boolean, onOrder: (JSONObject) -> Unit) {
    var showDialog by remember { mutableStateOf(false) }
    var name by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var customization by remember { mutableStateOf("") }
    Card(colors = CardDefaults.cardColors(containerColor = PoisonPanel), shape = RoundedCornerShape(12.dp)) {
        Column(Modifier.padding(15.dp)) {
            Text(product.optString("categoria", "PRODUTO").uppercase(), color = PoisonRed, fontSize = 10.sp, fontWeight = FontWeight.Bold)
            Text(product.optString("nome"), color = PoisonWhite, fontWeight = FontWeight.Bold, fontSize = 17.sp, modifier = Modifier.padding(top = 4.dp))
            Text(product.optString("descricao"), color = PoisonGray, fontSize = 13.sp, modifier = Modifier.padding(top = 5.dp))
            if (product.optString("aroma").isNotBlank()) Text("Aroma: ${product.optString("aroma")}", color = PoisonGray, fontSize = 12.sp, modifier = Modifier.padding(top = 5.dp))
            Row(Modifier.fillMaxWidth().padding(top = 10.dp), verticalAlignment = Alignment.CenterVertically) {
                Text(money(product.optString("preco")), color = PoisonWhite, fontSize = 18.sp, fontWeight = FontWeight.Bold)
                Spacer(Modifier.weight(1f))
                Button(onClick = { showDialog = true }, enabled = !busy, colors = ButtonDefaults.buttonColors(containerColor = PoisonRed)) { Text("PEDIR") }
            }
        }
    }
    if (showDialog) AlertDialog(
        onDismissRequest = { showDialog = false },
        containerColor = PoisonPanel,
        title = { Text("Solicitar produto", color = PoisonWhite) },
        text = {
            Column {
                FormField("Seu nome", name, { name = it })
                FormField("Telefone / WhatsApp", phone, { phone = it })
                if (product.optInt("personalizavel") == 1) FormField("Personalização / aroma", customization, { customization = it })
            }
        },
        confirmButton = { TextButton(onClick = { onOrder(JSONObject().put("id_produto", product.optInt("id_produto")).put("nome", name).put("telefone", phone).put("quantidade", 1).put("personalizacao", customization)); showDialog = false }) { Text("ENVIAR PEDIDO", color = PoisonRed) } },
        dismissButton = { TextButton(onClick = { showDialog = false }) { Text("CANCELAR", color = PoisonGray) } }
    )
}

@Composable
private fun AdminScreen(
    token: String,
    onLogin: (String, String) -> Unit,
    onLogout: () -> Unit,
    onMessage: (String) -> Unit,
    busy: Boolean
) {
    val scope = rememberCoroutineScope()
    var username by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var categories by remember { mutableStateOf(emptyList<JSONObject>()) }
    var adminServices by remember { mutableStateOf(emptyList<JSONObject>()) }
    var requestsText by remember { mutableStateOf("") }
    var categoryId by remember { mutableStateOf(0) }
    var serviceName by remember { mutableStateOf("") }
    var description by remember { mutableStateOf("") }
    var duration by remember { mutableStateOf("60") }
    var price by remember { mutableStateOf("0") }

    fun refreshAdmin() {
        scope.launch {
            val cat = ApiClient.get("categories")
            if (cat.optBoolean("ok")) {
                categories = cat.arrayOrEmpty("data").toListJson()
                if (categoryId == 0 && categories.isNotEmpty()) categoryId = categories.first().optInt("id_categoria")
            }
            val sr = ApiClient.get("admin_services", token)
            if (sr.optBoolean("ok")) adminServices = sr.arrayOrEmpty("data").toListJson() else onMessage(sr.optString("message"))
            val rq = ApiClient.get("admin_requests", token)
            if (rq.optBoolean("ok")) {
                requestsText = "Agendamentos: ${rq.arrayOrEmpty("agendamentos").length()} • Orçamentos: ${rq.arrayOrEmpty("orcamentos").length()}"
            }
        }
    }

    LaunchedEffect(token) { if (token.isNotBlank()) refreshAdmin() }

    if (token.isBlank()) {
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp)) {
            ScreenHeading("PAINEL POISON", "Acesso restrito à equipe autorizada.")
            FormField("Usuário", username, { username = it })
            OutlinedTextField(value = password, onValueChange = { password = it }, label = { Text("Senha") }, visualTransformation = PasswordVisualTransformation(), modifier = Modifier.fillMaxWidth().padding(vertical = 5.dp), colors = fieldColors())
            Button(onClick = { onLogin(username, password) }, enabled = !busy, modifier = Modifier.fillMaxWidth().padding(top = 10.dp), colors = ButtonDefaults.buttonColors(containerColor = PoisonRed)) {
                if (busy) CircularProgressIndicator(Modifier.size(18.dp), color = Color.White) else Text("ENTRAR NO PAINEL")
            }
            Text("O acesso é validado pelo banco de dados. Crie o primeiro administrador usando o utilitário PHP incluído no pacote.", color = PoisonGray, fontSize = 12.sp, modifier = Modifier.padding(top = 14.dp))
        }
    } else {
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text("ADMINISTRAÇÃO", color = PoisonRed, fontWeight = FontWeight.Bold)
                    Text("Gerencie serviços e acompanhe solicitações.", color = PoisonGray, fontSize = 12.sp)
                }
                TextButton(onClick = onLogout) { Text("SAIR", color = PoisonRed) }
            }
            Card(colors = CardDefaults.cardColors(containerColor = PoisonPanel), modifier = Modifier.fillMaxWidth().padding(vertical = 10.dp)) {
                Column(Modifier.padding(14.dp)) {
                    Text("RESUMO", color = PoisonRed, fontWeight = FontWeight.Bold)
                    Text(requestsText.ifBlank { "Carregando solicitações..." }, color = PoisonWhite, modifier = Modifier.padding(top = 5.dp))
                    TextButton(onClick = { refreshAdmin() }) { Text("ATUALIZAR", color = PoisonRed) }
                }
            }
            Text("NOVO SERVIÇO", color = PoisonRed, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 10.dp, bottom = 4.dp))
            if (categories.isNotEmpty()) {
                var expanded by remember { mutableStateOf(false) }
                val chosen = categories.firstOrNull { it.optInt("id_categoria") == categoryId }?.optString("nome") ?: "Selecione a categoria"
                Box {
                    OutlinedButton(onClick = { expanded = true }, modifier = Modifier.fillMaxWidth(), colors = ButtonDefaults.outlinedButtonColors(contentColor = PoisonWhite)) { Text(chosen) }
                    DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
                        categories.forEach { cat -> DropdownMenuItem(text = { Text(cat.optString("nome")) }, onClick = { categoryId = cat.optInt("id_categoria"); expanded = false }) }
                    }
                }
            }
            FormField("Nome do serviço", serviceName, { serviceName = it })
            FormField("Descrição", description, { description = it }, singleLine = false)
            FormField("Duração em minutos", duration, { duration = it })
            FormField("Valor base (ex.: 150.00)", price, { price = it })
            Button(onClick = {
                scope.launch {
                    val body = JSONObject().put("id_categoria", categoryId).put("nome", serviceName).put("descricao", description).put("duracao_minutos", duration.toIntOrNull() ?: 0).put("valor_base", price.replace(',', '.').toDoubleOrNull() ?: -1.0)
                    val result = ApiClient.post("admin_service_create", body, token)
                    onMessage(result.optString("message"))
                    if (result.optBoolean("ok")) { serviceName = ""; description = ""; duration = "60"; price = "0"; refreshAdmin() }
                }
            }, enabled = !busy && categories.isNotEmpty(), modifier = Modifier.fillMaxWidth().padding(top = 10.dp), colors = ButtonDefaults.buttonColors(containerColor = PoisonRed)) { Text("CADASTRAR SERVIÇO") }
            Text("SERVIÇOS CADASTRADOS", color = PoisonRed, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 22.dp, bottom = 8.dp))
            adminServices.forEach { s ->
                Card(colors = CardDefaults.cardColors(containerColor = PoisonPanel), modifier = Modifier.fillMaxWidth().padding(bottom = 8.dp)) {
                    Row(Modifier.padding(12.dp), verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) {
                            Text(s.optString("nome"), color = PoisonWhite, fontWeight = FontWeight.Bold)
                            Text("${s.optString("categoria")} • ${money(s.optString("valor_base"))} • ${s.optString("status")}", color = PoisonGray, fontSize = 11.sp)
                        }
                        TextButton(onClick = {
                            scope.launch {
                                val result = ApiClient.post("admin_service_toggle", JSONObject().put("id_servico", s.optInt("id_servico")), token)
                                onMessage(result.optString("message")); refreshAdmin()
                            }
                        }) { Text("ATIVAR / PAUSAR", color = PoisonRed, fontSize = 10.sp) }
                    }
                }
            }
        }
    }
}

@Composable
private fun ScreenHeading(title: String, subtitle: String, onRefresh: (() -> Unit)? = null) {
    Row(Modifier.fillMaxWidth().padding(top = 12.dp, bottom = 14.dp), verticalAlignment = Alignment.CenterVertically) {
        Column(Modifier.weight(1f)) {
            Text(title, color = PoisonWhite, fontWeight = FontWeight.Black, fontSize = 22.sp)
            Text(subtitle, color = PoisonGray, fontSize = 12.sp, lineHeight = 17.sp, modifier = Modifier.padding(top = 3.dp))
        }
        if (onRefresh != null) IconButton(onClick = onRefresh) { Icon(Icons.Default.Refresh, "Atualizar", tint = PoisonRed) }
    }
}

@Composable
private fun FormField(label: String, value: String, onValueChange: (String) -> Unit, singleLine: Boolean = true) {
    OutlinedTextField(
        value = value,
        onValueChange = onValueChange,
        label = { Text(label) },
        modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp),
        singleLine = singleLine,
        minLines = if (singleLine) 1 else 3,
        colors = fieldColors(),
        shape = RoundedCornerShape(10.dp)
    )
}

@Composable
private fun fieldColors() = OutlinedTextFieldDefaults.colors(
    focusedBorderColor = PoisonRed,
    unfocusedBorderColor = Color(0xFF41444A),
    focusedLabelColor = PoisonRed,
    unfocusedLabelColor = PoisonGray,
    focusedTextColor = PoisonWhite,
    unfocusedTextColor = PoisonWhite,
    cursorColor = PoisonRed
)

@Composable
private fun EmptyState(title: String, subtitle: String) {
    Column(Modifier.fillMaxWidth().padding(top = 35.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Icon(Icons.Default.CloudOff, null, tint = PoisonRed, modifier = Modifier.size(38.dp))
        Text(title, color = PoisonWhite, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 10.dp))
        Text(subtitle, color = PoisonGray, fontSize = 12.sp, modifier = Modifier.padding(top = 5.dp))
    }
}

private fun JSONArray.toListJson(): List<JSONObject> = (0 until length()).mapNotNull { optJSONObject(it) }
private fun List<Int>.toJsonArray(): JSONArray = JSONArray().also { array -> forEach { array.put(it) } }
private fun money(value: String): String {
    val amount = value.replace(',', '.').toDoubleOrNull() ?: 0.0
    return NumberFormat.getCurrencyInstance(Locale("pt", "BR")).format(amount)
}
private fun openWhatsApp(context: android.content.Context) {
    val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://wa.me/${AppConfig.WHATSAPP_NUMBER}"))
    runCatching { context.startActivity(intent) }
}
