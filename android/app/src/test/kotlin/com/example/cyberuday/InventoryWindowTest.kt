package com.example.cyberuday

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class InventoryWindowTest {
    @Test
    fun batchesAdvanceMonotonicallyAndNeverReturnASecondCopy() {
        val review = InventoryWindow("review-1", listOf("app.a", "app.b", "app.c"))
        assertEquals(3, review.total)
        assertFalse(review.includesProcessed("review-1", "app.a"))
        assertEquals(listOf("app.a", "app.b"), review.next(2))
        assertEquals(2, review.processed)
        assertTrue(review.includesProcessed("review-1", "app.b"))
        assertFalse(review.includesProcessed("other-review", "app.b"))
        assertFalse(review.includesProcessed("review-1", "app.c"))
        assertFalse(review.includesProcessed("review-1", "app.unknown"))
        assertEquals(listOf("app.c"), review.next(2))
        assertEquals(emptyList<String>(), review.next(2))
        assertEquals(3, review.processed)
    }

    @Test
    fun permissionNamesAreRequestedEvenWhenGrantStatusIsUnknown() {
        val rows = permissionSnapshot(
            arrayOf("android.permission.CAMERA", "android.permission.RECORD_AUDIO", "fixture.unknown"),
            intArrayOf(3, 1),
            2,
        )
        assertEquals("android.permission.CAMERA", rows[0]["name"])
        assertEquals(true, rows[0]["granted"])
        assertEquals(false, rows[1]["granted"])
        assertNull(rows[2]["granted"])
        assertNull(permissionSnapshot(arrayOf("fixture.unknown"), null, 2).single()["granted"])
        assertTrue(permissionSnapshot(null, null, 2).isEmpty())
    }
}
