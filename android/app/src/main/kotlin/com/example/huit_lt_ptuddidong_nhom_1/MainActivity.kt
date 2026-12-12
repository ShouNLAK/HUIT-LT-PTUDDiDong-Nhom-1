package com.example.huit_lt_ptuddidong_nhom_1

import android.content.ActivityNotFoundException
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Typeface
import android.graphics.pdf.PdfDocument
import android.graphics.pdf.PdfRenderer
import android.os.ParcelFileDescriptor
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.util.Base64
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.Executors
import kotlin.math.min
import kotlin.math.roundToInt

class MainActivity : FlutterActivity() {
    private val kenhCv = "jobconnect/cv_trinh_xem"
    private val boXuLyNen = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, kenhCv)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "renderPdfPages" -> {
                        val filePath = call.argument<String>("filePath")
                        val maxPages = call.argument<Int>("maxPages") ?: 10
                        val maxWidth = call.argument<Int>("maxWidth") ?: 1100
                        val format = call.argument<String>("format") ?: "png"
                        val quality = (call.argument<Int>("quality") ?: 92).coerceIn(40, 100)
                        if (filePath.isNullOrBlank()) {
                            result.error("INVALID_ARGS", "Thieu duong dan tep PDF.", null)
                            return@setMethodCallHandler
                        }
                        boXuLyNen.execute {
                            try {
                                val data = renderPdfPages(filePath, maxPages, maxWidth, format, quality)
                                runOnUiThread { result.success(data) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("PDF_RENDER_ERROR", e.localizedMessage ?: "Khong doc duoc PDF.", null)
                                }
                            }
                        }
                    }

                    "createPdfCv" -> {
                        val args = call.arguments as? Map<*, *>
                        if (args == null) {
                            result.error("INVALID_ARGS", "Thieu du lieu tao PDF.", null)
                            return@setMethodCallHandler
                        }
                        boXuLyNen.execute {
                            try {
                                val outPath = createPdfCv(args)
                                runOnUiThread { result.success(outPath) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("PDF_CREATE_ERROR", e.localizedMessage ?: "Khong tao duoc PDF.", null)
                                }
                            }
                        }
                    }

                    "openExternalFile" -> {
                        val filePath = call.argument<String>("filePath")
                        val mimeType = call.argument<String>("mimeType") ?: "*/*"
                        if (filePath.isNullOrBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        result.success(openExternalFile(filePath, mimeType))
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun renderPdfPages(
        filePath: String,
        maxPages: Int,
        maxWidth: Int,
        format: String,
        quality: Int
    ): Map<String, Any> {
        val file = File(filePath)
        if (!file.exists() || !file.canRead()) {
            throw IllegalArgumentException("Tep PDF khong ton tai.")
        }
        val descriptor = ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
        descriptor.use { pfd ->
            PdfRenderer(pfd).use { renderer ->
                val pageCount = renderer.pageCount
                val pagesToRender = min(pageCount, maxPages.coerceIn(1, 20))
                val pageBytesList = ArrayList<ByteArray>(pagesToRender)
                var firstWidth = 0
                var firstHeight = 0

                val compressFormat = if (format.equals("jpeg", ignoreCase = true) ||
                    format.equals("jpg", ignoreCase = true)
                ) {
                    Bitmap.CompressFormat.JPEG
                } else {
                    Bitmap.CompressFormat.PNG
                }

                for (index in 0 until pagesToRender) {
                    renderer.openPage(index).use { page ->
                        val targetWidth = min(maxWidth.coerceIn(480, 1440), (page.width * 2).coerceAtLeast(720))
                        val scale = targetWidth.toFloat() / page.width.coerceAtLeast(1).toFloat()
                        val targetHeight = (page.height * scale).roundToInt().coerceAtLeast(1)
                        if (index == 0) {
                            firstWidth = targetWidth
                            firstHeight = targetHeight
                        }

                        val bitmap = Bitmap.createBitmap(targetWidth, targetHeight, Bitmap.Config.ARGB_8888)
                        val canvas = Canvas(bitmap)
                        canvas.drawColor(Color.WHITE)
                        page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)

                        val out = ByteArrayOutputStream()
                        bitmap.compress(compressFormat, quality, out)
                        bitmap.recycle()
                        pageBytesList.add(out.toByteArray())
                    }
                }

                return mapOf(
                    "pageCount" to pageCount,
                    "renderedPages" to pagesToRender,
                    "width" to firstWidth,
                    "height" to firstHeight,
                    "pages" to pageBytesList
                )
            }
        }
    }

    private fun chuanBiTepChiaSe(tepGoc: File): File {
        val duongDanGoc = tepGoc.canonicalPath
        val thuMucHopLe = listOfNotNull(cacheDir, filesDir, getExternalFilesDir(null))
        val daTrongRoot = thuMucHopLe.any { root ->
            val duongDanRoot = root.canonicalPath
            duongDanGoc == duongDanRoot || duongDanGoc.startsWith(duongDanRoot + File.separator)
        }
        if (daTrongRoot) {
            return tepGoc
        }
        val thuMucChiaSe = File(cacheDir, "cv_share")
        if (!thuMucChiaSe.exists()) {
            thuMucChiaSe.mkdirs()
        }
        val tepDich = File(thuMucChiaSe, tepGoc.name)
        tepGoc.copyTo(tepDich, overwrite = true)
        return tepDich
    }

    private fun openExternalFile(filePath: String, mimeType: String): Boolean {
        return try {
            val file = File(filePath)
            if (!file.exists() || !file.isFile) return false
            val targetFile = chuanBiTepChiaSe(file)
            val authority = "$packageName.tep_cv_provider"
            val uri = FileProvider.getUriForFile(this, authority, targetFile)
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, mimeType)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(Intent.createChooser(intent, "Mo tep CV"))
            true
        } catch (_: ActivityNotFoundException) {
            false
        } catch (_: Exception) {
            false
        }
    }

    private fun createPdfCv(args: Map<*, *>): String {
        val outputPath = (args["duongDanXuat"] as? String)?.trim()
            ?: throw IllegalArgumentException("Thieu duong dan xuat PDF.")
        val mauCv = (args["mauCv"] as? String)?.trim() ?: "hai_cot_hien_dai"
        val mauChuDaoRaw = (args["mauChuDaoHex"] as? Number)?.toInt() ?: Color.parseColor("#1D4ED8")
        val accentColor = mauChuDaoRaw or (0xFF shl 24)

        val hoTen = ((args["hoTen"] as? String) ?: "").trim().ifEmpty { "UNG VIEN JOBCONNECT" }
        val chucDanh = ((args["chucDanh"] as? String) ?: "").trim().ifEmpty { "Chuyên viên" }
        val email = ((args["email"] as? String) ?: "").trim()
        val soDienThoai = ((args["soDienThoai"] as? String) ?: "").trim()
        val diaDiem = ((args["diaDiem"] as? String) ?: "").trim()
        val luongKyVong = ((args["luongKyVong"] as? String) ?: "").trim()
        val mucTieu = ((args["mucTieu"] as? String) ?: "").trim()
        val kinhNghiem = ((args["kinhNghiem"] as? String) ?: "").trim()
        val hocVan = ((args["hocVan"] as? String) ?: "").trim()
        val ngonNgu = ((args["ngonNgu"] as? String) ?: "").trim()
        val nguoiThamChieu = ((args["nguoiThamChieu"] as? String) ?: "").trim()
        val kyNang = ((args["kyNang"] as? List<*>) ?: emptyList<Any>())
            .mapNotNull { it?.toString()?.trim() }
            .filter { it.isNotEmpty() }
        val viTriMongMuon = ((args["viTriMongMuon"] as? List<*>) ?: emptyList<Any>())
            .mapNotNull { it?.toString()?.trim() }
            .filter { it.isNotEmpty() }

        val avatarBitmap = loadAvatarBitmap(
            args["duongDanAnh"] as? String,
            args["duLieuAnhBase64"] as? String
        )

        val document = PdfDocument()
        val pageWidth = 595
        val pageHeight = 842
        var pageIndex = 1
        var currentPage = document.startPage(
            PdfDocument.PageInfo.Builder(pageWidth, pageHeight, pageIndex).create()
        )
        var canvas = currentPage.canvas

        fun nextPage() {
            document.finishPage(currentPage)
            pageIndex += 1
            currentPage = document.startPage(
                PdfDocument.PageInfo.Builder(pageWidth, pageHeight, pageIndex).create()
            )
            canvas = currentPage.canvas
            canvas.drawColor(Color.WHITE)
        }

        // Vẽ các thao tác đã ghi theo từng trang; trang đầu vẽ lên trang đang mở, trang sau mở mới rồi gọi veNenTrang
        fun renderDong(cacDong: List<DongChay>, veNenTrang: () -> Unit) {
            val soTrang = cacDong.maxOf { it.trang.size }
            for (p in 0 until soTrang) {
                if (p > 0) {
                    nextPage()
                    veNenTrang()
                }
                for (d in cacDong) {
                    d.trang.getOrNull(p)?.forEach { it(canvas) }
                }
            }
        }

        try {
            canvas.drawColor(Color.WHITE)

            when (mauCv) {
                "hai_cot_hien_dai", "sang_tao_hai_sac" -> {
                    val isSolidSidebar = mauCv == "sang_tao_hai_sac"
                    val softBandColor = blendWithWhite(accentColor, 0.84f)
                    val softSidebarColor = if (isSolidSidebar) accentColor else blendWithWhite(accentColor, 0.87f)
                    val sidebarTextColor = if (isSolidSidebar) Color.WHITE else Color.parseColor("#1E293B")
                    val sidebarSubColor = if (isSolidSidebar) Color.parseColor("#E2E8F0") else Color.parseColor("#475569")
                    val sidebarTitleColor = if (isSolidSidebar) Color.WHITE else accentColor

                    if (!isSolidSidebar) {
                        val headerPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = softBandColor }
                        canvas.drawRect(0f, 34f, pageWidth.toFloat(), 150f, headerPaint)
                    } else {
                        val topBarPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = blendWithWhite(accentColor, 0.90f) }
                        canvas.drawRect(205f, 0f, pageWidth.toFloat(), 148f, topBarPaint)
                    }

                    // Rounded left sidebar
                    val sidebarRect = if (isSolidSidebar) {
                        RectF(0f, 0f, 205f, pageHeight.toFloat())
                    } else {
                        RectF(26f, 180f, 206f, pageHeight - 26f)
                    }
                    val sidebarPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = softSidebarColor }
                    if (isSolidSidebar) {
                        canvas.drawRect(sidebarRect, sidebarPaint)
                    } else {
                        canvas.drawRoundRect(sidebarRect, 22f, 22f, sidebarPaint)
                    }

                    // Circular avatar
                    val avatarCx = if (isSolidSidebar) 102f else 116f
                    val avatarCy = if (isSolidSidebar) 86f else 92f
                    val avatarR = 46f
                    drawCircleAvatar(canvas, avatarBitmap, hoTen, avatarCx, avatarCy, avatarR, accentColor)

                    // Name & subtitle at header right
                    val headerTextX = 232f
                    val headerMaxW = (pageWidth - headerTextX - 28f).toInt()
                    val namePaint = makeTextPaint(20.5f, Color.parseColor("#0F172A"), bold = true)
                    var hy = drawWrappedText(canvas, hoTen.uppercase(), headerTextX, 58f, headerMaxW, namePaint)
                    hy += 4f
                    val titlePaint = makeTextPaint(12.5f, accentColor, bold = true)
                    drawWrappedText(canvas, chucDanh, headerTextX, hy, headerMaxW, titlePaint)

                    // Sidebar content
                    val sbX = if (isSolidSidebar) 20f else 42f
                    val sbMaxW = if (isSolidSidebar) 165 else 148
                    val dongTrai = DongChay(
                        if (isSolidSidebar) 44f else 52f,
                        pageHeight - 40f,
                        if (isSolidSidebar) 154f else 204f
                    )
                    val sbPaint = makeTextPaint(9.5f, sidebarTextColor)

                    val contactItems = buildList {
                        if (soDienThoai.isNotEmpty()) add("SĐT: $soDienThoai")
                        if (email.isNotEmpty()) add("Email: $email")
                        if (diaDiem.isNotEmpty()) add("Khu vực: $diaDiem")
                        if (luongKyVong.isNotEmpty()) add("Kỳ vọng: $luongKyVong")
                    }
                    if (contactItems.isNotEmpty()) {
                        dongTrai.tieuDe("LIÊN HỆ", sbX, sbMaxW, sidebarTitleColor, sidebarSubColor)
                        for (c in contactItems) {
                            dongTrai.veChu(c, sbX, sbMaxW, sbPaint)
                            dongTrai.khoang(5f)
                        }
                        dongTrai.khoang(10f)
                    }

                    if (hocVan.isNotEmpty()) {
                        dongTrai.tieuDe("HỌC VẤN", sbX, sbMaxW, sidebarTitleColor, sidebarSubColor)
                        dongTrai.veChu(hocVan, sbX, sbMaxW, sbPaint)
                        dongTrai.khoang(14f)
                    }

                    if (kyNang.isNotEmpty()) {
                        dongTrai.tieuDe("KỸ NĂNG", sbX, sbMaxW, sidebarTitleColor, sidebarSubColor)
                        dongTrai.veChu(kyNang.joinToString("\n") { "• $it" }, sbX, sbMaxW, sbPaint)
                        dongTrai.khoang(14f)
                    }

                    if (viTriMongMuon.isNotEmpty()) {
                        dongTrai.tieuDe("VỊ TRÍ MỤC TIÊU", sbX, sbMaxW, sidebarTitleColor, sidebarSubColor)
                        dongTrai.veChu(viTriMongMuon.joinToString("\n") { "• $it" }, sbX, sbMaxW, sbPaint)
                        dongTrai.khoang(14f)
                    }

                    if (ngonNgu.isNotEmpty()) {
                        dongTrai.tieuDe("NGÔN NGỮ", sbX, sbMaxW, sidebarTitleColor, sidebarSubColor)
                        dongTrai.veChu(ngonNgu, sbX, sbMaxW, sbPaint)
                    }

                    // Right main column
                    val rightX = 232f
                    val rightW = (pageWidth - rightX - 28f).toInt()
                    val dongPhai = DongChay(48f, pageHeight - 44f, 186f)

                    val rightSections = buildList {
                        add("GIỚI THIỆU & MỤC TIÊU" to mucTieu.ifEmpty { "Mong muốn phát triển sự nghiệp bền vững và đóng góp giá trị thực tế cho doanh nghiệp." })
                        add("KINH NGHIỆM LÀM VIỆC & DỰ ÁN" to kinhNghiem.ifEmpty { "Chưa cập nhật kinh nghiệm chi tiết." })
                        if (nguoiThamChieu.isNotEmpty()) {
                            add("NGƯỜI THAM CHIẾU" to nguoiThamChieu)
                        }
                    }

                    for ((secTitle, secBody) in rightSections) {
                        dongPhai.tieuDe(secTitle, rightX, rightW, Color.parseColor("#0F172A"), Color.parseColor("#CBD5E1"))
                        for (para in secBody.split("\n")) {
                            val line = para.trim()
                            if (line.isEmpty()) {
                                dongPhai.khoang(6f)
                                continue
                            }
                            dongPhai.veChu(line, rightX, rightW, makeTextPaint(10.5f, Color.parseColor("#334155"), lineMult = 1.35f))
                            dongPhai.khoang(4f)
                        }
                        dongPhai.khoang(14f)
                    }

                    // Hai cột phân trang độc lập, ghi lại thao tác theo trang rồi vẽ chung; trang mới vẽ lại nền cột trái
                    renderDong(listOf(dongTrai, dongPhai)) {
                        if (isSolidSidebar) {
                            canvas.drawRect(0f, 0f, 205f, pageHeight.toFloat(), sidebarPaint)
                        } else {
                            canvas.drawRoundRect(RectF(26f, 26f, 206f, pageHeight - 26f), 22f, 22f, sidebarPaint)
                        }
                    }
                }

                "cong_nghe_noi_bat" -> {
                    // Dark slate header
                    val darkPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#0F172A") }
                    canvas.drawRect(0f, 0f, pageWidth.toFloat(), 148f, darkPaint)
                    val accentBar = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = accentColor }
                    canvas.drawRect(0f, 148f, pageWidth.toFloat(), 153f, accentBar)

                    drawCircleAvatar(canvas, avatarBitmap, hoTen, 68f, 74f, 36f, accentColor)
                    var hy = drawWrappedText(canvas, hoTen.uppercase(), 120f, 34f, 440, makeTextPaint(20f, Color.WHITE, bold = true))
                    hy += 4f
                    hy = drawWrappedText(canvas, chucDanh, 120f, hy, 440, makeTextPaint(12f, Color.parseColor("#93C5FD"), bold = true))
                    hy += 8f
                    val meta = listOf(soDienThoai, email, diaDiem).filter { it.isNotEmpty() }.joinToString("  •  ")
                    drawWrappedText(canvas, meta, 120f, hy, 440, makeTextPaint(9.5f, Color.parseColor("#CBD5E1")))

                    var cy = 176f
                    val bodyX = 36f
                    val bodyW = pageWidth - 72

                    if (kyNang.isNotEmpty()) {
                        cy = drawSectionHeader(canvas, "CÔNG NGHỆ & KỸ NĂNG CHUYÊN MÔN", bodyX, cy, bodyW, accentColor, Color.parseColor("#E2E8F0"))
                        cy = drawSkillChipsPdf(canvas, kyNang, bodyX, cy, bodyW, accentColor)
                        cy += 14f
                    }

                    val sections = listOf(
                        "MỤC TIÊU KỸ THUẬT" to mucTieu.ifEmpty { "Đang cập nhật." },
                        "KINH NGHIỆM DỰ ÁN & VẬN HÀNH" to kinhNghiem.ifEmpty { "Đang cập nhật." },
                        "HỌC VẤN & CHỨNG CHỈ" to hocVan.ifEmpty { "Đang cập nhật." },
                        "VỊ TRÍ ỨNG TUYỂN" to viTriMongMuon.joinToString(", ")
                    ).filter { it.second.isNotEmpty() }

                    val dong = DongChay(44f, pageHeight - 40f, cy)
                    for ((t, b) in sections) {
                        dong.tieuDe(t, bodyX, bodyW, Color.parseColor("#0F172A"), Color.parseColor("#CBD5E1"))
                        dong.veChu(b, bodyX, bodyW, makeTextPaint(10.5f, Color.parseColor("#1E293B"), lineMult = 1.35f))
                        dong.khoang(14f)
                    }
                    renderDong(listOf(dong)) { }
                }

                "chuyen_nghiep_lanh_dao" -> {
                    val barPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = accentColor }
                    canvas.drawRect(36f, 36f, 43f, 128f, barPaint)
                    drawCircleAvatar(canvas, avatarBitmap, hoTen, pageWidth - 72f, 82f, 36f, accentColor)

                    var hy = drawWrappedText(canvas, hoTen.uppercase(), 58f, 38f, 390, makeTextPaint(20f, Color.parseColor("#0F172A"), bold = true))
                    hy += 4f
                    hy = drawWrappedText(canvas, chucDanh, 58f, hy, 390, makeTextPaint(12.5f, accentColor, bold = true))
                    hy += 8f
                    val contact = listOf(soDienThoai, email, diaDiem, luongKyVong).filter { it.isNotEmpty() }.joinToString("  |  ")
                    drawWrappedText(canvas, contact, 58f, hy, 390, makeTextPaint(9.5f, Color.parseColor("#475569")))

                    var cy = 152f
                    val bx = 36f
                    val bw = pageWidth - 72
                    val sections = listOf(
                        "TÓM TẮT ĐIỀU HÀNH" to mucTieu.ifEmpty { "Đang cập nhật." },
                        "NĂNG LỰC CỐT LÕI" to kyNang.joinToString(" • "),
                        "KINH NGHIỆM QUẢN LÝ & LÀM VIỆC" to kinhNghiem.ifEmpty { "Đang cập nhật." },
                        "HỌC VẤN & CHỨNG CHỈ" to hocVan.ifEmpty { "Đang cập nhật." }
                    )
                    val dong = DongChay(44f, pageHeight - 40f, cy)
                    for ((t, b) in sections) {
                        if (b.isEmpty()) continue
                        dong.tieuDe(t, bx, bw, accentColor, Color.parseColor("#CBD5E1"))
                        dong.veChu(b, bx, bw, makeTextPaint(10.5f, Color.parseColor("#1E293B"), lineMult = 1.35f))
                        dong.khoang(14f)
                    }
                    renderDong(listOf(dong)) { }
                }

                "sinh_vien_tre_trung" -> {
                    val cardPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = blendWithWhite(accentColor, 0.88f) }
                    canvas.drawRoundRect(RectF(28f, 28f, pageWidth - 28f, 142f), 18f, 18f, cardPaint)
                    drawCircleAvatar(canvas, avatarBitmap, hoTen, 80f, 85f, 36f, accentColor)
                    var hy = drawWrappedText(canvas, hoTen, 132f, 44f, 405, makeTextPaint(19f, Color.parseColor("#0F172A"), bold = true))
                    hy += 4f
                    hy = drawWrappedText(canvas, chucDanh, 132f, hy, 405, makeTextPaint(12f, accentColor, bold = true))
                    hy += 6f
                    val contact = listOf(soDienThoai, email, diaDiem).filter { it.isNotEmpty() }.joinToString("  •  ")
                    drawWrappedText(canvas, contact, 132f, hy, 405, makeTextPaint(9.5f, Color.parseColor("#475569")))

                    var cy = 166f
                    val bx = 36f
                    val bw = pageWidth - 72
                    val sections = listOf(
                        "HỌC VẤN & CHỨNG CHỈ" to hocVan.ifEmpty { "Đang cập nhật." },
                        "MỤC TIÊU NGHỀ NGHIỆP" to mucTieu.ifEmpty { "Đang cập nhật." },
                        "KỸ NĂNG ĐÃ TÍCH LŨY" to kyNang.joinToString(" • "),
                        "KINH NGHIỆM THỰC TẬP & DỰ ÁN" to kinhNghiem.ifEmpty { "Đang cập nhật." }
                    )
                    val dong = DongChay(44f, pageHeight - 40f, cy)
                    for ((t, b) in sections) {
                        if (b.isEmpty()) continue
                        dong.tieuDe(t, bx, bw, accentColor, Color.parseColor("#E2E8F0"))
                        dong.veChu(b, bx, bw, makeTextPaint(10.5f, Color.parseColor("#1E293B"), lineMult = 1.35f))
                        dong.khoang(14f)
                    }
                    renderDong(listOf(dong)) { }
                }

                else -> {
                    // toi_gian_ats - Single column clean ATS standard
                    var cy = 42f
                    val bx = 42f
                    val bw = pageWidth - 84
                    cy = drawWrappedText(canvas, hoTen.uppercase(), bx, cy, bw, makeTextPaint(20f, Color.parseColor("#0F172A"), bold = true))
                    cy += 4f
                    cy = drawWrappedText(canvas, chucDanh, bx, cy, bw, makeTextPaint(12f, accentColor, bold = true))
                    cy += 6f
                    val info = listOf(soDienThoai, email, diaDiem, luongKyVong).filter { it.isNotEmpty() }.joinToString("  •  ")
                    cy = drawWrappedText(canvas, info, bx, cy, bw, makeTextPaint(9.5f, Color.parseColor("#475569")))
                    cy += 10f
                    val rule = Paint().apply { color = Color.parseColor("#0F172A"); strokeWidth = 1.5f }
                    canvas.drawLine(bx, cy, pageWidth - bx, cy, rule)
                    cy += 16f

                    val sections = listOf(
                        "MỤC TIÊU NGHỀ NGHIỆP" to mucTieu.ifEmpty { "Đang cập nhật." },
                        "KỸ NĂNG CHUYÊN MÔN" to kyNang.joinToString(" • "),
                        "KINH NGHIỆM LÀM VIỆC" to kinhNghiem.ifEmpty { "Đang cập nhật." },
                        "HỌC VẤN & CHỨNG CHỈ" to hocVan.ifEmpty { "Đang cập nhật." }
                    )
                    val dong = DongChay(44f, pageHeight - 40f, cy)
                    for ((t, b) in sections) {
                        if (b.isEmpty()) continue
                        dong.tieuDe(t, bx, bw, accentColor, Color.parseColor("#CBD5E1"))
                        dong.veChu(b, bx, bw, makeTextPaint(10.5f, Color.parseColor("#1E293B"), lineMult = 1.38f))
                        dong.khoang(14f)
                    }
                    renderDong(listOf(dong)) { }
                }
            }

            document.finishPage(currentPage)

            val outFile = File(outputPath)
            outFile.parentFile?.mkdirs()
            FileOutputStream(outFile).use { fos ->
                document.writeTo(fos)
            }
            return outFile.absolutePath
        } finally {
            document.close()
            avatarBitmap?.recycle()
        }
    }

    private fun makeTextPaint(
        sizeSp: Float,
        colorInt: Int,
        bold: Boolean = false,
        lineMult: Float = 1.25f
    ): TextPaint {
        return TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = sizeSp
            color = colorInt
            typeface = Typeface.create(Typeface.SANS_SERIF, if (bold) Typeface.BOLD else Typeface.NORMAL)
            letterSpacing = 0.01f
            // lineMult handled via StaticLayout
        }
    }

    private fun taoLayout(text: String, maxWidth: Int, paint: TextPaint): StaticLayout {
        return StaticLayout.Builder.obtain(text, 0, text.length, paint, maxWidth)
            .setAlignment(Layout.Alignment.ALIGN_NORMAL)
            .setLineSpacing(2.5f, 1.15f)
            .setIncludePad(false)
            .build()
    }

    // Một cột nội dung chảy qua nhiều trang: chỉ tính vị trí và ghi thao tác vẽ theo từng trang, chưa vẽ ngay
    private inner class DongChay(
        private val dauTrang: Float,
        private val day: Float,
        var y: Float
    ) {
        val trang = mutableListOf<MutableList<(Canvas) -> Unit>>(mutableListOf())

        private fun sangTrang() {
            trang.add(mutableListOf())
            y = dauTrang
        }

        fun khoang(h: Float) {
            y += h
        }

        // Tiêu đề phải còn chỗ cho khoảng 2 dòng nội dung, nếu không thì sang trang trước
        fun tieuDe(title: String, x: Float, width: Int, titleColor: Int, lineColor: Int) {
            val h = chieuCaoTieuDe(title, width)
            if (y > dauTrang && y + h + 36f > day) sangTrang()
            val y0 = y
            trang.last().add { c -> drawSectionHeader(c, title, x, y0, width, titleColor, lineColor) }
            y += h
        }

        // Vẽ dòng nào vừa thì vẽ, dòng còn lại sang trang mới; không cắt ngang giữa dòng
        fun veChu(text: String, x: Float, width: Int, paint: TextPaint) {
            if (text.isEmpty() || width <= 10) return
            val layout = taoLayout(text, width, paint)
            var dau = 0
            while (dau < layout.lineCount) {
                val coCho = day - y
                val topDau = layout.getLineTop(dau)
                var cuoi = dau - 1
                while (cuoi + 1 < layout.lineCount && layout.getLineBottom(cuoi + 1) - topDau <= coCho) cuoi++
                if (cuoi < dau) {
                    if (y > dauTrang) {
                        sangTrang()
                        continue
                    }
                    cuoi = dau // dòng cao hơn cả trang: vẽ ép để không lặp vô hạn
                }
                val top = topDau.toFloat()
                val bottom = layout.getLineBottom(cuoi).toFloat()
                val y0 = y
                trang.last().add { c ->
                    c.save()
                    c.translate(x, y0 - top)
                    c.clipRect(-4f, top, width + 4f, bottom)
                    layout.draw(c)
                    c.restore()
                }
                y += bottom - top
                dau = cuoi + 1
                if (dau < layout.lineCount) sangTrang()
            }
        }
    }

    private fun chieuCaoTieuDe(title: String, width: Int): Float {
        if (title.isEmpty() || width <= 10) return 4f + 8f
        val paint = makeTextPaint(11f, Color.BLACK, bold = true).apply { letterSpacing = 0.06f }
        return taoLayout(title, width, paint).height + 4f + 8f
    }

    private fun drawWrappedText(
        canvas: Canvas,
        text: String,
        x: Float,
        y: Float,
        maxWidth: Int,
        paint: TextPaint
    ): Float {
        if (text.isEmpty() || maxWidth <= 10) return y
        val layout = taoLayout(text, maxWidth, paint)
        canvas.save()
        canvas.translate(x, y)
        layout.draw(canvas)
        canvas.restore()
        return y + layout.height
    }

    private fun drawSectionHeader(
        canvas: Canvas,
        title: String,
        x: Float,
        y: Float,
        width: Int,
        titleColor: Int,
        lineColor: Int
    ): Float {
        val paint = makeTextPaint(11f, titleColor, bold = true).apply { letterSpacing = 0.06f }
        val nextY = drawWrappedText(canvas, title, x, y, width, paint) + 4f
        val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = lineColor
            strokeWidth = 1f
        }
        canvas.drawLine(x, nextY, x + width, nextY, linePaint)
        return nextY + 8f
    }

    private fun drawSkillChipsPdf(
        canvas: Canvas,
        skills: List<String>,
        startX: Float,
        startY: Float,
        maxWidth: Int,
        accentColor: Int
    ): Float {
        var cx = startX
        var cy = startY
        val pillBg = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = blendWithWhite(accentColor, 0.88f) }
        val pillPaint = makeTextPaint(9.5f, accentColor, bold = true)
        val padH = 10f
        val chipH = 20f
        val gap = 6f

        for (skill in skills.take(24)) {
            val tw = pillPaint.measureText(skill)
            val w = min(tw + padH * 2, maxWidth.toFloat())
            if (cx + w > startX + maxWidth) {
                cx = startX
                cy += chipH + gap
            }
            canvas.drawRoundRect(RectF(cx, cy, cx + w, cy + chipH), 10f, 10f, pillBg)
            canvas.drawText(skill, cx + padH, cy + 13.5f, pillPaint)
            cx += w + gap
        }
        return cy + chipH
    }

    private fun drawCircleAvatar(
        canvas: Canvas,
        bmp: Bitmap?,
        name: String,
        cx: Float,
        cy: Float,
        radius: Float,
        accentColor: Int
    ) {
        val ringPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE }
        canvas.drawCircle(cx, cy, radius + 3.5f, ringPaint)

        if (bmp != null) {
            val path = Path().apply { addCircle(cx, cy, radius, Path.Direction.CW) }
            canvas.save()
            canvas.clipPath(path)
            val srcSize = min(bmp.width, bmp.height)
            val left = (bmp.width - srcSize) / 2
            val top = (bmp.height - srcSize) / 2
            val src = android.graphics.Rect(left, top, left + srcSize, top + srcSize)
            val dst = RectF(cx - radius, cy - radius, cx + radius, cy + radius)
            canvas.drawBitmap(bmp, src, dst, Paint(Paint.FILTER_BITMAP_FLAG))
            canvas.restore()
        } else {
            val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = accentColor }
            canvas.drawCircle(cx, cy, radius, bgPaint)
            val initial = name.trim().firstOrNull()?.uppercase() ?: "J"
            val textPaint = makeTextPaint(radius * 0.78f, Color.WHITE, bold = true)
            textPaint.textAlign = Paint.Align.CENTER
            val fm = textPaint.fontMetrics
            val baseline = cy - (fm.ascent + fm.descent) / 2f
            canvas.drawText(initial, cx, baseline, textPaint)
        }
    }

    private fun blendWithWhite(color: Int, whiteRatio: Float): Int {
        val r = (Color.red(color) * (1f - whiteRatio) + 255f * whiteRatio).roundToInt().coerceIn(0, 255)
        val g = (Color.green(color) * (1f - whiteRatio) + 255f * whiteRatio).roundToInt().coerceIn(0, 255)
        val b = (Color.blue(color) * (1f - whiteRatio) + 255f * whiteRatio).roundToInt().coerceIn(0, 255)
        return Color.rgb(r, g, b)
    }

    private fun tinhInSampleSize(options: BitmapFactory.Options, maxSize: Int): Int {
        val height = options.outHeight
        val width = options.outWidth
        var inSampleSize = 1
        if (height > maxSize || width > maxSize) {
            val halfHeight = height / 2
            val halfWidth = width / 2
            while (halfHeight / inSampleSize >= maxSize && halfWidth / inSampleSize >= maxSize) {
                inSampleSize *= 2
            }
        }
        return inSampleSize
    }

    private fun loadAvatarBitmap(filePath: String?, base64DataUri: String?): Bitmap? {
        try {
            if (!filePath.isNullOrBlank()) {
                val f = File(filePath)
                if (f.exists() && f.isFile) {
                    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                    BitmapFactory.decodeFile(f.absolutePath, bounds)
                    val opts = BitmapFactory.Options().apply {
                        inSampleSize = tinhInSampleSize(bounds, 512)
                    }
                    BitmapFactory.decodeFile(f.absolutePath, opts)?.let { return it }
                }
            }
            if (!base64DataUri.isNullOrBlank()) {
                val idx = base64DataUri.indexOf("base64,")
                val raw = if (idx >= 0) base64DataUri.substring(idx + 7) else base64DataUri
                val bytes = Base64.decode(raw, Base64.DEFAULT)
                if (bytes.isNotEmpty()) {
                    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                    BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
                    val opts = BitmapFactory.Options().apply {
                        inSampleSize = tinhInSampleSize(bounds, 512)
                    }
                    return BitmapFactory.decodeByteArray(bytes, 0, bytes.size, opts)
                }
            }
        } catch (_: Throwable) {
        }
        return null
    }
}
