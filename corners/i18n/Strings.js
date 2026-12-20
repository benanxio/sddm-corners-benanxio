.pragma library

// All user-visible text. To add a language, copy a block and translate it.
var tables = {
    en: {
        locale: "en_US",
        user: "username",
        password: "password",
        login: "Log in",
        sleep: "Sleep",
        restart: "Restart",
        shutdown: "Shut\nDown",
        denied: "Access denied.\nIntruder or clumsy fingers?",
        background: "Background",
        backgrounds: { davidview: "Through David's eyes", luna: "Moon", lunadual: "Moon (dual)", milkyway: "Milky Way", mountain: "Mountain", glacier: "Glacier", leaves: "Leaves" },
        phrases: [
            "You're back. Did you fix the bug or just hide it?",
            "Come in. I promise not to read your commit history",
            "Pushing to main on a Friday? Bold",
            "Your code compiles. Don't get excited yet",
            "I've seen your console.logs. We need to talk",
            "That div is not going to center itself",
            "Secure connection. For now",
            "Another night, another deploy. Don't make me clean up the mess",
            "node_modules weighs more than your dreams, choom",
            "Before you refactor everything, breathe",
            "This system's ICE is good. Your passwords, we'll see",
            "Trust no one. Least of all 'works on my machine'",
            "There's a TODO that has been waiting for months",
            "Wake up. The build won't fix itself",
            "Save your work. I'm not recovering it for you",
            "Coffee first, or break production right away?",
            "The moon can wait. Your pull requests can't",
            "I've got your back. You cover the tests"
        ]
    },
    es: {
        locale: "es_ES",
        user: "usuario",
        password: "contraseña",
        login: "Conectar",
        sleep: "Suspender",
        restart: "Reiniciar",
        shutdown: "Apagar",
        denied: "Acceso denegado.\n¿Intruso o dedos torpes?",
        background: "Fondo",
        backgrounds: { davidview: "A través de David", luna: "Luna", lunadual: "Luna dual", milkyway: "Vía Láctea", mountain: "Montaña", glacier: "Glaciar", leaves: "Hojas" },
        phrases: [
            "Volviste. ¿Arreglaste el bug o solo lo escondiste?",
            "Entra. Prometo no mirar tu historial de commits",
            "¿Push a main un viernes? Qué valiente",
            "Tu código compila. No te emociones todavía",
            "He visto tus console.log. Tenemos que hablar",
            "Ese div no se va a centrar solo",
            "Conexión segura. Por ahora",
            "Otra noche, otro deploy. No me hagas limpiar el desastre",
            "node_modules pesa más que tus sueños, choom",
            "Antes de refactorizar todo, respira",
            "El hielo de este sistema es bueno. Tus contraseñas, veremos",
            "No confíes en nadie. Menos en 'funciona en mi máquina'",
            "Hay un TODO esperándote desde hace meses",
            "Despierta. La build no se va a arreglar sola",
            "Guarda tu trabajo. No pienso recuperarlo por ti",
            "¿Café primero o rompemos producción directamente?",
            "La luna puede esperar. Tus pull requests, no",
            "Te cubro la espalda. Tú cubre los tests"
        ]
    }
}

// configured: "auto" (or empty), "en", "es"...  systemLocale: e.g. "es_PE"
function get(configured, systemLocale) {
    var code = configured ? String(configured) : "auto"
    if (code === "auto") code = String(systemLocale).substring(0, 2)
    return tables[code] || tables.en
}
