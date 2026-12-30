package com.nexora.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import kotlin.math.abs
import kotlin.random.Random

class RoadGameActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = android.graphics.Color.rgb(10, 12, 17)
        window.navigationBarColor = android.graphics.Color.rgb(10, 12, 17)
        setContent { RoadTripGame() }
    }
}

private data class House(val side: Int, val depth: Float, val tone: Int)

@Composable
private fun RoadTripGame() {
    var carX by remember { mutableFloatStateOf(0f) }
    var distance by remember { mutableIntStateOf(0) }
    var speed by remember { mutableFloatStateOf(0.42f) }
    var paused by remember { mutableStateOf(false) }
    var houses by remember { mutableStateOf((0 until 14).map { House(if (it % 2 == 0) -1 else 1, it / 14f, it % 3) }) }

    LaunchedEffect(paused) {
        while (!paused) {
            delay(40)
            distance++
            houses = houses.map { it.copy(depth = it.depth + speed * 0.0045f) }
                .filter { it.depth < 1.08f } +
                (if (houses.count { it.side == -1 } < 7) listOf(House(-1, 0f, Random.nextInt(3))) else emptyList()) +
                (if (houses.count { it.side == 1 } < 7) listOf(House(1, 0f, Random.nextInt(3))) else emptyList())
        }
    }

    MaterialTheme(colorScheme = darkColorScheme(primary = Color(0xFFB78BFF), background = Color(0xFF0A0C11))) {
        Column(Modifier.fillMaxSize().background(Color(0xFF0A0C11))) {
            Row(Modifier.fillMaxWidth().padding(horizontal = 20.dp, vertical = 14.dp), verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text("OPEN ROAD", color = Color(0xFFB78BFF), fontSize = 11.sp, letterSpacing = 3.sp, fontWeight = FontWeight.Bold)
                    Text("Endless Drive", color = Color.White, fontSize = 23.sp, fontWeight = FontWeight.Bold)
                }
                Column(horizontalAlignment = Alignment.End) {
                    Text("DISTANCE", color = Color(0xFF9695A2), fontSize = 9.sp, letterSpacing = 2.sp)
                    Text("${distance / 25} m", color = Color.White, fontSize = 20.sp, fontWeight = FontWeight.Bold)
                }
            }
            Box(Modifier.weight(1f).fillMaxWidth().padding(horizontal = 8.dp)) {
                Canvas(Modifier.fillMaxSize().pointerInput(paused) {
                    detectDragGestures { change, drag ->
                        change.consume()
                        if (!paused) carX = (carX + drag.x / size.width * 2.1f).coerceIn(-0.72f, 0.72f)
                    }
                }) {
                    val w = size.width
                    val h = size.height
                    drawRect(Color(0xFF92A88A), size = size)
                    drawRect(Color(0xFF71866C), topLeft = Offset(0f, h * 0.52f), size = Size(w, h * 0.48f))
                    // Road perspective
                    val horizon = h * 0.23f
                    val vanishing = Offset(w * 0.5f, horizon)
                    val roadTop = w * 0.10f
                    val roadBottom = w * 0.94f
                    val leftTop = w * 0.45f
                    val rightTop = w * 0.55f
                    val leftBottom = (w - roadBottom) / 2f
                    val rightBottom = w - leftBottom
                    val road = androidx.compose.ui.graphics.Path().apply {
                        moveTo(leftTop, horizon); lineTo(rightTop, horizon)
                        lineTo(rightBottom, h); lineTo(leftBottom, h); close()
                    }
                    drawPath(road, Color(0xFF34363C))
                    // Road shoulders
                    drawLine(Color(0xFFE2D6B7), Offset(leftTop, horizon), Offset(leftBottom, h), strokeWidth = 3f)
                    drawLine(Color(0xFFE2D6B7), Offset(rightTop, horizon), Offset(rightBottom, h), strokeWidth = 3f)
                    // Dashed center line
                    for (i in 0..9) {
                        val z = ((i / 10f + (distance % 100) / 100f) % 1f)
                        val y = horizon + (h - horizon) * z * z
                        val half = (w * 0.012f + z * w * 0.012f)
                        val dash = 5f + z * 28f
                        drawLine(Color(0xFFE8E4D9), Offset(w * 0.5f, y), Offset(w * 0.5f, y + dash), strokeWidth = half)
                    }
                    // Houses on both sides, shrinking toward the horizon
                    houses.forEach { house ->
                        val z = house.depth.coerceIn(0f, 1f)
                        val y = horizon + (h - horizon) * z * z
                        val scale = 0.16f + z * 0.92f
                        val xBase = if (house.side < 0) w * (0.35f - z * 0.25f) else w * (0.65f + z * 0.25f)
                        val hw = w * 0.075f * scale
                        val hh = h * 0.13f * scale
                        val x = if (house.side < 0) xBase - hw else xBase
                        val colors = listOf(Color(0xFFB7A18B), Color(0xFFD0B98D), Color(0xFF9C9B91))
                        drawRect(colors[house.tone], Offset(x, y - hh), Size(hw, hh))
                        val roof = androidx.compose.ui.graphics.Path().apply {
                            moveTo(x - hw * 0.12f, y - hh); lineTo(x + hw * 0.5f, y - hh * 1.55f)
                            lineTo(x + hw * 1.12f, y - hh); close()
                        }
                        drawPath(roof, Color(0xFF67534B))
                        drawRect(Color(0xFF514B45), Offset(x + hw * 0.4f, y - hh * 0.45f), Size(hw * 0.2f, hh * 0.45f))
                    }
                    // Player car, fixed near the bottom; drag steers it
                    val cx = w * (0.5f + carX * 0.34f)
                    val cy = h * 0.83f
                    val cw = w * 0.19f
                    val ch = h * 0.105f
                    drawRoundRect(Color(0xFF15151B), Offset(cx - cw * 0.58f, cy - ch * 0.42f), Size(cw * 1.16f, ch * 1.25f), androidx.compose.ui.geometry.CornerRadius(18f))
                    drawRoundRect(Color(0xFF9C5BDB), Offset(cx - cw / 2f, cy - ch / 2f), Size(cw, ch), androidx.compose.ui.geometry.CornerRadius(18f))
                    drawRoundRect(Color(0xFF30233F), Offset(cx - cw * 0.29f, cy - ch * 0.37f), Size(cw * 0.58f, ch * 0.38f), androidx.compose.ui.geometry.CornerRadius(10f))
                    drawRect(Color(0xFFFFE6A2), Offset(cx - cw * 0.43f, cy + ch * 0.28f), Size(cw * 0.18f, ch * 0.09f))
                    drawRect(Color(0xFFFFE6A2), Offset(cx + cw * 0.25f, cy + ch * 0.28f), Size(cw * 0.18f, ch * 0.09f))
                }
                if (paused) {
                    Surface(color = Color(0xCC101018), shape = RoundedCornerShape(20.dp), modifier = Modifier.align(Alignment.Center)) {
                        Text("PAUSED", color = Color.White, fontWeight = FontWeight.Bold, letterSpacing = 3.sp, modifier = Modifier.padding(horizontal = 28.dp, vertical = 18.dp))
                    }
                }
            }
            Row(Modifier.fillMaxWidth().padding(18.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Text("Drag left or right to steer", color = Color(0xFF9695A2), fontSize = 12.sp, modifier = Modifier.weight(1f))
                OutlinedButton(onClick = { paused = !paused }, shape = RoundedCornerShape(14.dp)) {
                    Text(if (paused) "RESUME" else "PAUSE", letterSpacing = 1.sp)
                }
            }
        }
    }
}
