package ua.asfinia.mitsuri

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity

// FlutterFragmentActivity (а не FlutterActivity) потрібна для local_auth — вхід за відбитком
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // 🔒 Ховає вміст щоденника в списку останніх застосунків і блокує скріншоти.
        // Щоб дозволити скріншоти — прибери цей рядок.
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )
    }
}
