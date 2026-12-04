package com.example.cyberuday

internal class InventoryWindow(val id: String, private val packages: List<String>) {
    val total: Int get() = packages.size
    var processed = 0
        private set

    fun next(batchSize: Int): List<String> {
        val end = (processed + batchSize).coerceAtMost(total)
        return packages.subList(processed, end).also { processed = end }
    }

    fun includesProcessed(requestedId: String?, name: String): Boolean =
        id == requestedId && packages.binarySearch(name).let { it in 0 until processed }
}

internal fun permissionSnapshot(
    names: Array<String>?,
    flags: IntArray?,
    grantedBit: Int,
): List<Map<String, Any?>> = names.orEmpty().mapIndexed { index, name ->
    mapOf(
        "name" to name,
        "granted" to flags?.getOrNull(index)?.let { it and grantedBit != 0 },
    )
}
