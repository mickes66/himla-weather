package com.himlaweather.app

import java.io.File
import java.util.Locale

/**
 * Texterna ur strings.xml utan Android (enhetstesterna har inga resurser):
 * [dir] "values" (engelska, grundtexterna) eller "values-sv" …; saknas en
 * text där gäller values/ som i appen. Resurs-id blir namn via R.string.
 */
class TestWords(dir: String, override val use24: Boolean = true) : Words {
    private val names = R.string::class.java.fields.associate { it.getInt(null) to it.name }
    private val texts = read("values") + if (dir == "values") emptyMap() else read(dir)
    override val locale: Locale = Locale.forLanguageTag(if (dir == "values") "en" else dir.removePrefix("values-"))

    override fun get(id: Int, vararg args: Any): String {
        val name = names[id] ?: error("okänd resurs $id")
        val template = texts[name] ?: error("$name saknas i strings.xml")
        return String.format(Locale.ROOT, template, *args)
    }

    private companion object {
        fun read(dir: String): Map<String, String> =
            Regex("""<string name="(\w+)">(.*?)</string>""", RegexOption.DOT_MATCHES_ALL)
                .findAll(File("src/main/res/$dir/strings.xml").readText())
                .associate { it.groupValues[1] to unescape(it.groupValues[2]) }

        fun unescape(s: String) = s.replace("\\'", "'").replace("\\\"", "\"").replace("\\n", "\n")
            .replace("&lt;", "<").replace("&gt;", ">").replace("&amp;", "&")
    }
}
