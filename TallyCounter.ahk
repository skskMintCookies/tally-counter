#SingleInstance Force

class AppError extends Error {
}

class CollectionUtil {
    static CompareNumber(left, right) {
        return left < right ? -1 : left > right ? 1 : 0
    }

    static Sort(array, compare) {
        index := 2
        while index <= array.Length {
            current := array[index]
            position := index - 1
            while position >= 1 && compare.Call(array[position], current) > 0 {
                array[position + 1] := array[position]
                position -= 1
            }
            array[position + 1] := current
            index += 1
        }
        return array
    }
}

class TextCodec {
    static Encode(value) {
        value := StrReplace(value, "\", "\\")
        value := StrReplace(value, "`t", "\t")
        value := StrReplace(value, "`r", "\r")
        value := StrReplace(value, "`n", "\n")
        return value
    }

    static Decode(value) {
        result := ""
        i := 1
        length := StrLen(value)
        while i <= length {
            ch := SubStr(value, i, 1)
            if ch != "\" {
                result .= ch
                i += 1
                continue
            }
            if i = length {
                throw AppError("不正なエスケープシーケンスです。")
            }
            next := SubStr(value, i + 1, 1)
            switch next {
                case "\": result .= "\"
                case "t": result .= "`t"
                case "r": result .= "`r"
                case "n": result .= "`n"
                default: throw AppError("不正なエスケープシーケンスです。")
            }
            i += 2
        }
        return result
    }

}

class Validators {
    static RequireName(value) {
        value := Trim(value)
        if value = ""
            throw AppError("名称は空にできません。")
        return value
    }

    static ParseInteger(value, fieldName) {
        value := Trim(value)
        if !RegExMatch(value, "^-?\d+$")
            throw AppError(fieldName "は整数で入力してください。")
        negative := SubStr(value, 1, 1) = "-"
        digits := negative ? SubStr(value, 2) : value
        digits := LTrim(digits, "0")
        if digits = ""
            digits := "0"
        limit := negative ? "9223372036854775808" : "9223372036854775807"
        if StrLen(digits) > StrLen(limit) || (StrLen(digits) = StrLen(limit) && StrCompare(digits, limit) > 0)
            throw AppError(fieldName "が64ビット整数の範囲を超えています。")
        return value + 0
    }

    static ParsePositiveInteger(value, fieldName) {
        number := this.ParseInteger(value, fieldName)
        if number <= 0
            throw AppError(fieldName "は1以上にしてください。")
        return number
    }

    static ParseNonNegativeInteger(value, fieldName) {
        number := this.ParseInteger(value, fieldName)
        if number < 0
            throw AppError(fieldName "は0以上にしてください。")
        return number
    }

    static ParseBoolean(value, fieldName) {
        number := this.ParseInteger(value, fieldName)
        if number != 0 && number != 1
            throw AppError(fieldName "は0または1でなければなりません。")
        return number
    }

    static ParseNullableInteger(value, fieldName) {
        value := Trim(value)
        if value = ""
            return ""
        return this.ParseInteger(value, fieldName)
    }

    static RequireColor(value) {
        value := StrUpper(Trim(value))
        if !RegExMatch(value, "^[0-9A-F]{6}$")
            throw AppError("色は6桁の16進RGBで入力してください。")
        return value
    }

    static SafeAdd(left, right) {
        max := 9223372036854775807
        min := -9223372036854775807 - 1
        if right > 0 && left > max - right
            throw AppError("整数値が64ビット整数の上限を超えます。")
        if right < 0 && left < min - right
            throw AppError("整数値が64ビット整数の下限を超えます。")
        return left + right
    }

    static DifferenceOrBlank(left, right) {
        max := 9223372036854775807
        min := -9223372036854775807 - 1
        if right < 0 && left > max + right
            return ""
        if right > 0 && left < min + right
            return ""
        return left - right
    }
}


class AppColors {
    static Black := "000000"
    static Charcoal := "424242"
    static InactiveText := "666666"
    static CategoryDefault := "808080"
    static Gray := "9E9E9E"
    static LightGray := "BDBDBD"
    static DeepRed := "B71C1C"
    static Red := "F44336"
    static Pink := "E91E63"
    static Purple := "9C27B0"
    static DeepPurple := "673AB7"
    static Indigo := "3F51B5"
    static CounterDefault := "0078D4"
    static Blue := "2196F3"
    static LightBlue := "03A9F4"
    static Cyan := "00BCD4"
    static Teal := "009688"
    static Green := "4CAF50"
    static LightGreen := "8BC34A"
    static Lime := "CDDC39"
    static Yellow := "FFEB3B"
    static Amber := "FFC107"
    static Orange := "FF9800"
    static DeepOrange := "FF5722"
    static Brown := "795548"
    static BlueGray := "607D8B"
    static DarkBlue := "0D47A1"
    static DarkGreen := "1B5E20"
    static WindowBackground := "F5F5F5"
    static ContentBackground := "FFFFFF"
    static PrimaryText := "202020"
    static PrimaryAction := "0078D4"
    static PrimaryActionPressed := "0D47A1"
    static PrimaryActionHot := "006CBE"
    static PrimaryActionText := "FFFFFF"
    static ErrorText := "B00020"
}

class ColorUtil {
    static Palette() {
        return [
            AppColors.Black, AppColors.Charcoal, AppColors.InactiveText, AppColors.CategoryDefault, AppColors.Gray, AppColors.LightGray, AppColors.DeepRed,
            AppColors.Red, AppColors.Pink, AppColors.Purple, AppColors.DeepPurple, AppColors.Indigo, AppColors.CounterDefault, AppColors.Blue,
            AppColors.LightBlue, AppColors.Cyan, AppColors.Teal, AppColors.Green, AppColors.LightGreen, AppColors.Lime, AppColors.Yellow,
            AppColors.Amber, AppColors.Orange, AppColors.DeepOrange, AppColors.Brown, AppColors.BlueGray, AppColors.DarkBlue, AppColors.DarkGreen
        ]
    }

    static ToColorRef(value) {
        value := Validators.RequireColor(value)
        red := Integer("0x" SubStr(value, 1, 2))
        green := Integer("0x" SubStr(value, 3, 2))
        blue := Integer("0x" SubStr(value, 5, 2))
        return red | (green << 8) | (blue << 16)
    }
}

class ListViewCustomDraw {
    static NotificationCode := -12
    static PointerSize64Bit := 8
    static DrawStagePrePaint := 0x00000001
    static DrawStagePostPaint := 0x00000002
    static DrawStageItemPrePaint := 0x00010001
    static DrawStageSubItemPrePaint := 0x00030001
    static ResultDefault := 0x00000000
    static ResultNewFont := 0x00000002
    static ResultNotifyItemDraw := 0x00000020
    static ResultNotifyPostPaint := 0x00000010
    static ResultNotifySubItemDraw := 0x00000020
    static DrawStageOffset32Bit := 12
    static DrawStageOffset64Bit := 24
    static DeviceContextOffset32 := 16
    static DeviceContextOffset64 := 32
    static ItemSpecOffset32Bit := 36
    static ItemSpecOffset64Bit := 56
    static TextColorOffset32Bit := 48
    static TextColorOffset64Bit := 80
    static SubItemOffset32Bit := 56
    static SubItemOffset64Bit := 88
    static AutoHotkeyRowBase := 1

    static Offset(offset32Bit, offset64Bit) {
        return A_PtrSize = this.PointerSize64Bit ? offset64Bit : offset32Bit
    }

    static Stage(lParam) {
        offset := this.Offset(this.DrawStageOffset32Bit, this.DrawStageOffset64Bit)
        return NumGet(lParam, offset, "UInt")
    }

    static DeviceContext(lParam) {
        return NumGet(lParam, this.Offset(this.DeviceContextOffset32, this.DeviceContextOffset64), "Ptr")
    }

    static Row(lParam) {
        offset := this.Offset(this.ItemSpecOffset32Bit, this.ItemSpecOffset64Bit)
        return NumGet(lParam, offset, "UPtr") + this.AutoHotkeyRowBase
    }

    static SubItem(lParam) {
        offset := this.Offset(this.SubItemOffset32Bit, this.SubItemOffset64Bit)
        return NumGet(lParam, offset, "Int")
    }

    static SetTextColor(lParam, color) {
        offset := this.Offset(this.TextColorOffset32Bit, this.TextColorOffset64Bit)
        NumPut("UInt", ColorUtil.ToColorRef(color), lParam, offset)
    }
}

class ListViewGroups {
    static InsertGroupMessage := 0x1091
    static EnableGroupViewMessage := 0x109D
    static RemoveAllGroupsMessage := 0x10A0
    static SetItemMessage := 0x104C
    static GetGroupRectMessage := 0x1062
    static GroupHeaderRect := 1
    static GroupHeaderMask := 0x00000001
    static GroupIdMask := 0x00000010
    static ItemGroupIdMask := 0x00000100
    static AppendGroup := -1
    static OperationFailed := 0xFFFFFFFF
    static ResultMask := 0xFFFFFFFF
    static GroupSize32 := 96
    static GroupSize64 := 152
    static GroupIdOffset32 := 24
    static GroupIdOffset64 := 36
    static GroupHeaderOffset := 8
    static ItemSize32 := 60
    static ItemSize64 := 88
    static ItemIndexOffset := 4
    static ItemGroupOffset32 := 40
    static ItemGroupOffset64 := 52
    static DrawTypeOffset32 := 60
    static DrawTypeOffset64 := 92
    static DrawItem := 0

    static SetEnabled(list, enabled) {
        if (SendMessage(this.EnableGroupViewMessage, enabled, 0, list.Hwnd) & this.ResultMask) = this.OperationFailed
            throw AppError("カテゴリ別表示を切り替えられません。")
    }

    static Clear(list) {
        this.SetEnabled(list, false)
        list.Delete()
        SendMessage(this.RemoveAllGroupsMessage, 0, 0, list.Hwnd)
    }

    static Insert(list, id, name) {
        group := Buffer(ListViewCustomDraw.Offset(this.GroupSize32, this.GroupSize64), 0)
        NumPut("UInt", group.Size, "UInt", this.GroupHeaderMask | this.GroupIdMask, group)
        NumPut("Ptr", StrPtr(name), group, this.GroupHeaderOffset)
        NumPut("Int", id, group, ListViewCustomDraw.Offset(this.GroupIdOffset32, this.GroupIdOffset64))
        if (SendMessage(this.InsertGroupMessage, this.AppendGroup, group.Ptr, list.Hwnd) & this.ResultMask) = this.OperationFailed
            throw AppError("カテゴリの見出しを追加できません。")
    }

    static Assign(list, row, groupId) {
        item := Buffer(ListViewCustomDraw.Offset(this.ItemSize32, this.ItemSize64), 0)
        NumPut("UInt", this.ItemGroupIdMask, item)
        NumPut("Int", row - ListViewCustomDraw.AutoHotkeyRowBase, item, this.ItemIndexOffset)
        NumPut("Int", groupId, item, ListViewCustomDraw.Offset(this.ItemGroupOffset32, this.ItemGroupOffset64))
        if !SendMessage(this.SetItemMessage, 0, item.Ptr, list.Hwnd)
            throw AppError("カウンターをカテゴリに配置できません。")
    }

    static DrawType(lParam) {
        return NumGet(lParam, ListViewCustomDraw.Offset(this.DrawTypeOffset32, this.DrawTypeOffset64), "UInt")
    }

    static HeaderRect(list, groupId) {
        rect := Buffer(UiLayout.RectSize, 0)
        NumPut("Int", this.GroupHeaderRect, rect, UiLayout.RectTopOffset)
        return SendMessage(this.GetGroupRectMessage, groupId, rect.Ptr, list.Hwnd) ? rect : ""
    }

    static HeaderHeight(list, groupId, name) {
        rect := this.HeaderRect(list, groupId)
        if IsObject(rect) {
            height := NumGet(rect, UiLayout.RectBottomOffset, "Int") - NumGet(rect, UiLayout.RectTopOffset, "Int")
            if height > 0
                return UiLayout.ToLogical(height)
        }
        return UiLayout.TextSize(list, name)[2] + 2 * UiLayout.Gap
    }
}

class ListViewGroupDraw {
    static GetBackgroundColorMessage := 0x1000
    static DrawSingleLine := 0x0020
    static DrawVerticalCenter := 0x0004
    static DrawEndEllipsis := 0x8000
    static TransparentBackground := 1
    static StockDcBrush := 18
    static BorderHeightMetric := 6
    static EmptyRegion := 1

    static DrawHeaders(list, groups, dc) {
        if !groups.Count
            return
        client := Buffer(UiLayout.RectSize, 0)
        header := Buffer(UiLayout.RectSize, 0)
        headerHwnd := SendMessage(UiLayout.ListHeaderMessage, 0, 0, list.Hwnd)
        if !DllCall("User32\GetClientRect", "Ptr", list.Hwnd, "Ptr", client) || !DllCall("User32\GetWindowRect", "Ptr", headerHwnd, "Ptr", header)
            throw AppError("カテゴリ見出しの表示領域を取得できません。")
        DllCall("User32\MapWindowPoints", "Ptr", 0, "Ptr", list.Hwnd, "Ptr", header, "UInt", UiLayout.RectPointCount)
        top := Max(0, NumGet(header, UiLayout.RectBottomOffset, "Int"))
        right := NumGet(client, UiLayout.RectRightOffset, "Int")
        bottom := NumGet(client, UiLayout.RectBottomOffset, "Int")
        if right <= 0 || bottom <= top
            return
        saved := DllCall("Gdi32\SaveDC", "Ptr", dc, "Int")
        if !saved
            throw AppError("カテゴリ見出しの描画状態を保存できません。")
        try {
            region := DllCall("Gdi32\IntersectClipRect", "Ptr", dc, "Int", 0, "Int", top, "Int", right, "Int", bottom, "Int")
            if !region
                throw AppError("カテゴリ見出しの描画領域を設定できません。")
            if region = this.EmptyRegion
                return
            brush := DllCall("Gdi32\GetStockObject", "Int", this.StockDcBrush, "Ptr")
            background := SendMessage(this.GetBackgroundColorMessage, 0, 0, list.Hwnd)
            font := SendMessage(UiLayout.GetFontMessage, 0, 0, list.Hwnd)
            if font
                DllCall("Gdi32\SelectObject", "Ptr", dc, "Ptr", font, "Ptr")
            DllCall("Gdi32\SetBkMode", "Ptr", dc, "Int", this.TransparentBackground)
            for groupId, group in groups {
                rect := ListViewGroups.HeaderRect(list, groupId)
                if IsObject(rect) && DllCall("Gdi32\RectVisible", "Ptr", dc, "Ptr", rect, "Int")
                    this.DrawHeader(dc, brush, background, rect, group)
            }
        } finally {
            DllCall("Gdi32\RestoreDC", "Ptr", dc, "Int", saved)
        }
    }

    static DrawHeader(dc, brush, background, rect, group) {
        left := NumGet(rect, 0, "Int")
        top := NumGet(rect, UiLayout.RectTopOffset, "Int")
        right := NumGet(rect, UiLayout.RectRightOffset, "Int")
        bottom := NumGet(rect, UiLayout.RectBottomOffset, "Int")
        if right <= left || bottom <= top
            return
        DllCall("Gdi32\SetDCBrushColor", "Ptr", dc, "UInt", background, "UInt")
        DllCall("User32\FillRect", "Ptr", dc, "Ptr", rect, "Ptr", brush)
        padding := UiLayout.ToPixels(UiLayout.CompactGap)
        textLeft := left + padding
        textRight := right - padding
        if textRight <= textLeft
            return
        flags := this.DrawSingleLine | UiLayout.DrawNoPrefix
        textRect := Buffer(UiLayout.RectSize, 0)
        DllCall("User32\DrawTextW", "Ptr", dc, "Str", group.Name, "Int", UiLayout.NullTerminatedTextLength, "Ptr", textRect, "UInt", flags | UiLayout.DrawCalculateRect, "Int")
        textWidth := NumGet(textRect, UiLayout.RectRightOffset, "Int")
        NumPut("Int", textLeft, "Int", top, "Int", textRight, "Int", bottom, textRect)
        DllCall("Gdi32\SetTextColor", "Ptr", dc, "UInt", ColorUtil.ToColorRef(group.Color), "UInt")
        DllCall("User32\DrawTextW", "Ptr", dc, "Str", group.Name, "Int", UiLayout.NullTerminatedTextLength, "Ptr", textRect, "UInt", flags | this.DrawVerticalCenter | this.DrawEndEllipsis, "Int")
        lineLeft := textLeft + textWidth + padding
        if lineLeft < textRight {
            lineHeight := Min(bottom - top, SysGet(this.BorderHeightMetric))
            lineTop := top + (bottom - top - lineHeight) // 2
            NumPut("Int", lineLeft, "Int", lineTop, "Int", textRight, "Int", lineTop + lineHeight, textRect)
            DllCall("Gdi32\SetDCBrushColor", "Ptr", dc, "UInt", ColorUtil.ToColorRef(AppColors.LightGray), "UInt")
            DllCall("User32\FillRect", "Ptr", dc, "Ptr", textRect, "Ptr", brush)
        }
    }
}

class PrimaryButtonDraw {
    static RectOffset32 := 20
    static RectOffset64 := 40
    static ButtonStateMessage := 0x00F2
    static PressedState := 0x0004
    static FocusState := 0x0008
    static HotState := 0x0200
    static DrawCenter := 0x0001
    static TransparentBackground := 1
    static SkipDefault := 0x00000004

    static Draw(control, lParam) {
        if ListViewCustomDraw.Stage(lParam) != ListViewCustomDraw.DrawStagePrePaint || !control.Enabled
            return ListViewCustomDraw.ResultDefault
        dc := ListViewCustomDraw.DeviceContext(lParam)
        source := lParam + ListViewCustomDraw.Offset(this.RectOffset32, this.RectOffset64)
        rect := Buffer(UiLayout.RectSize, 0)
        left := NumGet(source, 0, "Int")
        top := NumGet(source, UiLayout.RectTopOffset, "Int")
        right := NumGet(source, UiLayout.RectRightOffset, "Int")
        bottom := NumGet(source, UiLayout.RectBottomOffset, "Int")
        if right <= left || bottom <= top
            return ListViewCustomDraw.ResultDefault
        NumPut("Int", left, "Int", top, "Int", right, "Int", bottom, rect)
        state := SendMessage(this.ButtonStateMessage, 0, 0, control.Hwnd)
        color := state & this.PressedState ? AppColors.PrimaryActionPressed : state & this.HotState ? AppColors.PrimaryActionHot : AppColors.PrimaryAction
        brush := DllCall("Gdi32\CreateSolidBrush", "UInt", ColorUtil.ToColorRef(color), "Ptr")
        if !brush
            throw AppError("加算ボタンの背景色を作成できません。")
        saved := 0
        try {
            saved := DllCall("Gdi32\SaveDC", "Ptr", dc, "Int")
            if !saved
                throw AppError("加算ボタンの描画状態を保存できません。")
            if !DllCall("User32\FillRect", "Ptr", dc, "Ptr", rect, "Ptr", brush)
                throw AppError("加算ボタンの背景を描画できません。")
            font := SendMessage(UiLayout.GetFontMessage, 0, 0, control.Hwnd)
            if font
                DllCall("Gdi32\SelectObject", "Ptr", dc, "Ptr", font, "Ptr")
            DllCall("Gdi32\SetBkMode", "Ptr", dc, "Int", this.TransparentBackground)
            DllCall("Gdi32\SetTextColor", "Ptr", dc, "UInt", ColorUtil.ToColorRef(AppColors.PrimaryActionText), "UInt")
            text := control.Text
            flags := this.DrawCenter | UiLayout.DrawNoPrefix
            textRect := Buffer(UiLayout.RectSize, 0)
            NumPut("Int", right - left, textRect, UiLayout.RectRightOffset)
            textHeight := DllCall("User32\DrawTextW", "Ptr", dc, "Str", text, "Int", UiLayout.NullTerminatedTextLength, "Ptr", textRect, "UInt", flags | UiLayout.DrawCalculateRect, "Int")
            textTop := top + Max(0, (bottom - top - textHeight) // 2)
            NumPut("Int", left, "Int", textTop, "Int", right, "Int", bottom, textRect)
            DllCall("User32\DrawTextW", "Ptr", dc, "Str", text, "Int", UiLayout.NullTerminatedTextLength, "Ptr", textRect, "UInt", flags, "Int")
        } finally {
            if saved
                DllCall("Gdi32\RestoreDC", "Ptr", dc, "Int", saved)
            DllCall("Gdi32\DeleteObject", "Ptr", brush)
        }
        return this.SkipDefault
    }
}

class UiLayout {
    static Inset := 16
    static Gap := 8
    static SectionGap := 16
    static CompactGap := 4
    static CompactExtraWidth := 60
    static CompactExtraHeight := 30
    static IntegerSample := "−9223372036854775808"
    static StandardDpi := 96
    static PointsPerInch := 72
    static WindowFont := "Segoe UI"
    static WindowFontSize := 10
    static NameFontSize := 16
    static NameWeight := 600
    static RegularWeight := 400
    static CompactCountFontSize := 22
    static PreferredCountFontSize := 54
    static CountWeight := 700
    static ButtonMultilineStyle := "+0x2000"
    static ButtonNotifyStyle := "+0x4000"
    static TextVerticalCenterStyle := "+0x200"
    static TextNoPrefixStyle := "+0x80"
    static TextEditControlStyle := "+0x2000"
    static GetFontMessage := 0x0031
    static DrawCalculateRect := 0x0400
    static DrawNoPrefix := 0x0800
    static DrawWordBreak := 0x0010
    static NullTerminatedTextLength := -1
    static DrawEditControl := 0x2000
    static LogFontSize := 92
    static RectSize := 16
    static RectTopOffset := 4
    static RectRightOffset := 8
    static RectBottomOffset := 12
    static ListWidthMessage := 0x101D
    static ListSetWidthMessage := 0x101E
    static ListStringWidthMessage := 0x1057
    static ListHeaderMessage := 0x101F
    static ListGetItemRectMessage := 0x100E
    static ListItemBounds := 0
    static CheckBoxIndicatorMetric := 71
    static VerticalScrollWidthMetric := 2
    static HorizontalScrollHeightMetric := 3
    static NearestMonitor := 2
    static MonitorInfoSize := 40
    static MonitorWorkRectOffset := 20
    static WindowStyleIndex := -16
    static HorizontalScrollStyle := 0x00100000
    static VerticalScrollStyle := 0x00200000
    static PositionNoZOrder := 0x0004
    static PositionNoActivate := 0x0010
    static PositionNoRedraw := 0x0008
    static PositionNoCopyBits := 0x0100
    static RedrawInvalidate := 0x0001
    static RedrawErase := 0x0004
    static RedrawAllChildren := 0x0080
    static RedrawUpdateNow := 0x0100
    static RedrawFrame := 0x0400
    static PointSize := 8
    static PointCount := 1
    static RectPointCount := 2

    static Configure(gui) {
        gui.SetFont("s" this.WindowFontSize, this.WindowFont)
        gui.BackColor := AppColors.WindowBackground
        gui.MarginX := this.Inset
        gui.MarginY := this.Inset
        gui.Opt("+Resize")
    }

    static ToLogical(pixels) {
        return Ceil(pixels * this.StandardDpi / A_ScreenDPI)
    }

    static ToPixels(logical) {
        return Round(logical * A_ScreenDPI / this.StandardDpi)
    }

    static Height(control) {
        control.GetPos(, , , &height)
        return height
    }

    static TextSize(control, text, fontSize := 0, wrapWidth := 0, additionalFlags := 0) {
        hwnd := IsObject(control) ? control.Hwnd : control
        text := text = "" ? " " : text
        dc := DllCall("User32\GetDC", "Ptr", hwnd, "Ptr")
        if !dc
            throw AppError("文字の表示寸法を取得できません。")
        createdFont := 0
        previousFont := 0
        try {
            font := SendMessage(this.GetFontMessage, 0, 0, hwnd)
            if fontSize {
                logFont := Buffer(this.LogFontSize, 0)
                if !DllCall("Gdi32\GetObjectW", "Ptr", font, "Int", logFont.Size, "Ptr", logFont, "Int")
                    throw AppError("フォント情報を取得できません。")
                NumPut("Int", -Round(fontSize * A_ScreenDPI / this.PointsPerInch), logFont)
                createdFont := DllCall("Gdi32\CreateFontIndirectW", "Ptr", logFont, "Ptr")
                if !createdFont
                    throw AppError("フォントを作成できません。")
                font := createdFont
            }
            if font {
                previousFont := DllCall("Gdi32\SelectObject", "Ptr", dc, "Ptr", font, "Ptr")
                if !previousFont
                    throw AppError("フォントを選択できません。")
            }
            rect := Buffer(this.RectSize, 0)
            flags := this.DrawCalculateRect | this.DrawNoPrefix | additionalFlags
            if wrapWidth > 0 {
                NumPut("Int", this.ToPixels(wrapWidth), rect, this.RectRightOffset)
                flags |= this.DrawWordBreak
            }
            if !DllCall("User32\DrawTextW", "Ptr", dc, "Str", text, "Int", this.NullTerminatedTextLength, "Ptr", rect, "UInt", flags, "Int")
                throw AppError("文字の表示寸法を計算できません。")
            return [this.ToLogical(NumGet(rect, this.RectRightOffset, "Int")), this.ToLogical(NumGet(rect, this.RectBottomOffset, "Int"))]
        } finally {
            if previousFont
                DllCall("Gdi32\SelectObject", "Ptr", dc, "Ptr", previousFont)
            if createdFont
                DllCall("Gdi32\DeleteObject", "Ptr", createdFont)
            DllCall("User32\ReleaseDC", "Ptr", hwnd, "Ptr", dc)
        }
    }

    static ButtonSize(control) {
        size := this.TextSize(control, control.Text)
        return [size[1] + 2 * this.Gap, size[2] + 2 * this.CompactGap]
    }

    static EditHeight(control, lines := 1) {
        return this.TextSize(control, "国")[2] * lines + 2 * this.CompactGap
    }

    static DisplayTextHeight(control, width) {
        return this.TextSize(control, control.Text, 0, width, this.DrawEditControl)[2] + 2 * this.CompactGap
    }

    static CheckBoxHeight(control, width) {
        indicator := this.ToLogical(SysGet(this.CheckBoxIndicatorMetric)) + this.Gap
        return Max(indicator, this.TextSize(control, control.Text, 0, Max(1, width - indicator))[2]) + 2 * this.CompactGap
    }

    static RowWidth(controls) {
        width := 0
        for control in controls
            width += this.ButtonSize(control)[1]
        return width + Max(0, controls.Length - 1) * this.Gap
    }

    static RowHeight(controls) {
        height := 0
        for control in controls
            height := Max(height, this.ButtonSize(control)[2])
        return height
    }

    static SetText(control, text) {
        if !(control.Text == text "")
            control.Text := text
    }

    static Place(control, x, y, width, height := "") {
        view := UiViewport.Views[control.Gui.Hwnd]
        view.Placements.Push({Control: control, X: x, Y: y, Width: width, Height: height})
    }

    static PlaceVisibility(control, visible) {
        view := UiViewport.Views[control.Gui.Hwnd]
        view.Visibility.Push({Control: control, Visible: visible})
    }

    static ApplyPlacement(placement, offsetX, offsetY) {
        control := placement.Control
        hwnd := control.Hwnd
        gui := control.Gui
        rect := Buffer(this.RectSize, 0)
        if !DllCall("User32\GetWindowRect", "Ptr", hwnd, "Ptr", rect)
            throw AppError("表示要素の位置を取得できません。")
        parent := DllCall("User32\GetParent", "Ptr", hwnd, "Ptr")
        DllCall("User32\MapWindowPoints", "Ptr", 0, "Ptr", parent, "Ptr", rect, "UInt", this.RectPointCount)
        oldX := NumGet(rect, 0, "Int")
        oldY := NumGet(rect, this.RectTopOffset, "Int")
        oldWidth := NumGet(rect, this.RectRightOffset, "Int") - oldX
        oldHeight := NumGet(rect, this.RectBottomOffset, "Int") - oldY
        x := placement.X - offsetX
        y := placement.Y - offsetY
        point := Buffer(this.PointSize, 0)
        NumPut("Int", this.ToPixels(x), "Int", this.ToPixels(y), point)
        DllCall("User32\MapWindowPoints", "Ptr", gui.Hwnd, "Ptr", parent, "Ptr", point, "UInt", this.PointCount)
        pixelX := NumGet(point, 0, "Int")
        pixelY := NumGet(point, this.RectTopOffset, "Int")
        pixelWidth := this.ToPixels(placement.Width)
        pixelHeight := placement.Height = "" ? oldHeight : this.ToPixels(placement.Height)
        if pixelX = oldX && pixelY = oldY && pixelWidth = oldWidth && pixelHeight = oldHeight
            return
        if control.Type = "Tab3" {
            control.Move(x, y, placement.Width, placement.Height)
            return
        }
        flags := this.PositionNoZOrder | this.PositionNoActivate | this.PositionNoRedraw | this.PositionNoCopyBits
        if !DllCall("User32\SetWindowPos", "Ptr", hwnd, "Ptr", 0, "Int", pixelX, "Int", pixelY, "Int", pixelWidth, "Int", pixelHeight, "UInt", flags)
            throw AppError("表示要素の配置を変更できません。")
    }

    static Redraw(hwnd, frame := false) {
        flags := this.RedrawInvalidate | this.RedrawErase | this.RedrawAllChildren | this.RedrawUpdateNow
        if frame
            flags |= this.RedrawFrame
        if !DllCall("User32\RedrawWindow", "Ptr", hwnd, "Ptr", 0, "Ptr", 0, "UInt", flags)
            throw AppError("画面を再描画できません。")
    }

    static PlaceButtons(controls, right, y, height) {
        index := controls.Length
        while index >= 1 {
            control := controls[index]
            width := this.ButtonSize(control)[1]
            right -= width
            UiLayout.Place(control, right, y, width, height)
            right -= this.Gap
            index -= 1
        }
    }

    static ClientPixels(gui) {
        rect := Buffer(this.RectSize, 0)
        if !DllCall("User32\GetClientRect", "Ptr", gui.Hwnd, "Ptr", rect)
            throw AppError("ウィンドウの表示領域を取得できません。")
        return [NumGet(rect, this.RectRightOffset, "Int"), NumGet(rect, this.RectBottomOffset, "Int")]
    }

    static LogicalClient(pixels) {
        return Max(1, Floor(pixels * this.StandardDpi / A_ScreenDPI))
    }

    static WindowRect(gui) {
        rect := Buffer(this.RectSize, 0)
        if !DllCall("User32\GetWindowRect", "Ptr", gui.Hwnd, "Ptr", rect)
            throw AppError("ウィンドウの位置を取得できません。")
        return [NumGet(rect, 0, "Int"), NumGet(rect, this.RectTopOffset, "Int"), NumGet(rect, this.RectRightOffset, "Int"), NumGet(rect, this.RectBottomOffset, "Int")]
    }

    static MonitorWorkRect(gui) {
        monitor := DllCall("User32\MonitorFromWindow", "Ptr", gui.Hwnd, "UInt", this.NearestMonitor, "Ptr")
        info := Buffer(this.MonitorInfoSize, 0)
        NumPut("UInt", info.Size, info)
        if !monitor || !DllCall("User32\GetMonitorInfoW", "Ptr", monitor, "Ptr", info)
            throw AppError("モニターの作業領域を取得できません。")
        offset := this.MonitorWorkRectOffset
        return [NumGet(info, offset, "Int"), NumGet(info, offset + this.RectTopOffset, "Int"), NumGet(info, offset + this.RectRightOffset, "Int"), NumGet(info, offset + this.RectBottomOffset, "Int")]
    }

    static ScrollBars(gui) {
        style := DllCall("User32\GetWindowLongW", "Ptr", gui.Hwnd, "Int", this.WindowStyleIndex, "UInt")
        return [!!(style & this.HorizontalScrollStyle), !!(style & this.VerticalScrollStyle)]
    }

    static WorkArea(gui) {
        work := this.MonitorWorkRect(gui)
        window := this.WindowRect(gui)
        client := this.ClientPixels(gui)
        bars := this.ScrollBars(gui)
        if bars[2]
            client[1] += SysGet(this.VerticalScrollWidthMetric)
        if bars[1]
            client[2] += SysGet(this.HorizontalScrollHeightMetric)
        frameWidth := Max(0, window[3] - window[1] - client[1])
        frameHeight := Max(0, window[4] - window[2] - client[2])
        return [this.LogicalClient(work[3] - work[1] - frameWidth), this.LogicalClient(work[4] - work[2] - frameHeight)]
    }

    static Constrain(gui) {
        if DllCall("User32\IsIconic", "Ptr", gui.Hwnd) || DllCall("User32\IsZoomed", "Ptr", gui.Hwnd)
            return
        work := this.MonitorWorkRect(gui)
        window := this.WindowRect(gui)
        width := Min(window[3] - window[1], work[3] - work[1])
        height := Min(window[4] - window[2], work[4] - work[2])
        x := Max(work[1], Min(window[1], work[3] - width))
        y := Max(work[2], Min(window[2], work[4] - height))
        if x != window[1] || y != window[2] || width != window[3] - window[1] || height != window[4] - window[2] {
            if !DllCall("User32\SetWindowPos", "Ptr", gui.Hwnd, "Ptr", 0, "Int", x, "Int", y, "Int", width, "Int", height, "UInt", this.PositionNoZOrder | this.PositionNoActivate)
                throw AppError("ウィンドウを作業領域に収められません。")
        }
    }

    static Show(gui, width, height, hidden) {
        available := this.WorkArea(gui)
        gui.Show(Format("{}w{} h{}", hidden ? "Hide " : "", Max(1, Min(Ceil(width), available[1])), Max(1, Min(Ceil(height), available[2]))))
        this.Constrain(gui)
    }

    static ListContentWidth(list, count) {
        width := 0
        Loop count
            width += this.ListColumnWidthPixels(list, A_Index)
        return this.ToLogical(width + SysGet(this.VerticalScrollWidthMetric)) + 2 * this.CompactGap
    }

    static ListColumnWidthPixels(list, column) {
        return SendMessage(this.ListWidthMessage, column - 1, 0, list.Hwnd)
    }

    static ListTextWidthPixels(list, text) {
        text := text ""
        return SendMessage(this.ListStringWidthMessage, 0, StrPtr(text), list.Hwnd) + this.ToPixels(2 * this.Gap)
    }

    static ListHeaderWidthPixels(list, column) {
        header := SendMessage(this.ListHeaderMessage, 0, 0, list.Hwnd)
        return this.ToPixels(this.TextSize(header, list.GetText(0, column))[1] + 2 * this.Gap)
    }

    static ListHeaderWidth(list, count) {
        width := 0
        Loop count
            width += this.ListHeaderWidthPixels(list, A_Index)
        return this.ToLogical(width + SysGet(this.VerticalScrollWidthMetric)) + 2 * this.CompactGap
    }

    static SetListColumnWidthPixels(list, column, width) {
        if !SendMessage(this.ListSetWidthMessage, column - 1, width, list.Hwnd)
            throw AppError("一覧の列幅を設定できません。")
    }

    static FitColumns(list, count) {
        Loop count {
            column := A_Index
            list.ModifyCol(column, "AutoHdr")
            width := Max(this.ListHeaderWidthPixels(list, column), this.ListColumnWidthPixels(list, column)) + this.ToPixels(this.Gap)
            this.SetListColumnWidthPixels(list, column, width)
        }
        this.SetListColumnWidthPixels(list, count + 1, 0)
    }

    static ListMinimumHeight(list, rows := 1) {
        header := SendMessage(this.ListHeaderMessage, 0, 0, list.Hwnd)
        rect := Buffer(this.RectSize, 0)
        headerHeight := 0
        if header && DllCall("User32\GetWindowRect", "Ptr", header, "Ptr", rect)
            headerHeight := this.ToLogical(NumGet(rect, this.RectBottomOffset, "Int") - NumGet(rect, UiLayout.RectTopOffset, "Int"))
        if list.GetCount() {
            NumPut("Int", this.ListItemBounds, rect)
            if SendMessage(this.ListGetItemRectMessage, 0, rect.Ptr, list.Hwnd)
                return headerHeight + rows * this.ToLogical(NumGet(rect, this.RectBottomOffset, "Int") - NumGet(rect, UiLayout.RectTopOffset, "Int")) + this.Gap
        }
        lineHeight := this.TextSize(list, "国")[2]
        return Max(headerHeight, lineHeight) + rows * lineHeight + this.Gap
    }
}

class UiViewport {
    static HorizontalScrollMessage := 0x0114
    static VerticalScrollMessage := 0x0115
    static ExitSizeMoveMessage := 0x0232
    static DisplayChangeMessage := 0x007E
    static SettingChangeMessage := 0x001A
    static HorizontalBar := 0
    static VerticalBar := 1
    static ScrollInfoSize := 28
    static ScrollRangePagePosition := 0x0007
    static ScrollTrackPosition := 0x0010
    static ScrollTrackPositionOffset := 24
    static ScrollLineBack := 0
    static ScrollLineForward := 1
    static ScrollPageBack := 2
    static ScrollPageForward := 3
    static ScrollThumbPosition := 4
    static ScrollThumbTrack := 5
    static ScrollStart := 6
    static ScrollEnd := 7
    static LowWordMask := 0xFFFF
    static Views := Map()
    static Registered := false

    __New(gui, layout, afterLayout := "") {
        this.Gui := gui
        this.Layout := layout
        this.AfterLayout := afterLayout
        this.Placements := []
        this.Visibility := []
        this.X := 0
        this.Y := 0
        this.ContentWidth := 0
        this.ContentHeight := 0
        this.ClientWidth := 0
        this.ClientHeight := 0
        this.Busy := false
        this.PendingRefresh := false
        this.PendingSize := ""
        this.Shown := false
        UiViewport.Views[gui.Hwnd] := this
        if !UiViewport.Registered {
            OnMessage(UiViewport.HorizontalScrollMessage, ObjBindMethod(UiViewport, "OnScroll"))
            OnMessage(UiViewport.VerticalScrollMessage, ObjBindMethod(UiViewport, "OnScroll"))
            OnMessage(UiViewport.ExitSizeMoveMessage, ObjBindMethod(UiViewport, "OnEnvironmentChanged"))
            OnMessage(UiViewport.DisplayChangeMessage, ObjBindMethod(UiViewport, "OnEnvironmentChanged"))
            OnMessage(UiViewport.SettingChangeMessage, ObjBindMethod(UiViewport, "OnEnvironmentChanged"))
            UiViewport.Registered := true
        }
        gui.OnEvent("Size", ObjBindMethod(this, "OnSize"))
    }

    Show(width, height) {
        if this.Busy {
            this.PendingSize := [width, height]
            return
        }
        initial := !this.Shown
        this.Busy := true
        try {
            this.X := 0
            this.Y := 0
            this.ShowBars(false, false)
            UiLayout.Show(this.Gui, width, height, initial)
            this.Shown := true
        } finally {
            this.Busy := false
        }
        this.Refresh()
        if initial {
            this.Gui.Show()
            UiLayout.Redraw(this.Gui.Hwnd, true)
        }
    }

    Close() {
        this.Shown := false
        UiViewport.Views.Delete(this.Gui.Hwnd)
    }

    OnSize(gui, minMax, width, height) {
        if minMax != -1 && this.Shown && !this.Busy && (width != this.ClientWidth || height != this.ClientHeight)
            this.Refresh()
    }

    ShowBars(horizontal, vertical) {
        bars := UiLayout.ScrollBars(this.Gui)
        if horizontal != bars[1] {
            if !DllCall("User32\ShowScrollBar", "Ptr", this.Gui.Hwnd, "Int", UiViewport.HorizontalBar, "Int", horizontal)
                throw AppError("水平スクロールバーの表示状態を変更できません。")
        }
        if vertical != bars[2] {
            if !DllCall("User32\ShowScrollBar", "Ptr", this.Gui.Hwnd, "Int", UiViewport.VerticalBar, "Int", vertical)
                throw AppError("垂直スクロールバーの表示状態を変更できません。")
        }
    }

    Refresh() {
        if !this.Shown || DllCall("User32\IsIconic", "Ptr", this.Gui.Hwnd)
            return
        if this.Busy {
            this.PendingRefresh := true
            return
        }
        this.Busy := true
        this.PendingRefresh := false
        try {
            pixels := UiLayout.ClientPixels(this.Gui)
            barWidth := SysGet(UiLayout.VerticalScrollWidthMetric)
            barHeight := SysGet(UiLayout.HorizontalScrollHeightMetric)
            bars := UiLayout.ScrollBars(this.Gui)
            fullWidth := pixels[1] + (bars[2] ? barWidth : 0)
            fullHeight := pixels[2] + (bars[1] ? barHeight : 0)
            horizontal := false
            vertical := false
            Loop {
                width := UiLayout.LogicalClient(fullWidth - (vertical ? barWidth : 0))
                height := UiLayout.LogicalClient(fullHeight - (horizontal ? barHeight : 0))
                extent := this.Layout.Call(width, height, false)
                nextHorizontal := horizontal || extent[1] > width
                nextVertical := vertical || extent[2] > height
                if nextHorizontal = horizontal && nextVertical = vertical
                    break
                horizontal := nextHorizontal
                vertical := nextVertical
            }
            this.ShowBars(horizontal, vertical)
            pixels := UiLayout.ClientPixels(this.Gui)
            width := UiLayout.LogicalClient(pixels[1])
            height := UiLayout.LogicalClient(pixels[2])
            this.Placements := []
            this.Visibility := []
            extent := this.Layout.Call(width, height, true)
            this.ClientWidth := width
            this.ClientHeight := height
            this.ContentWidth := extent[1]
            this.ContentHeight := extent[2]
            this.X := Min(this.X, Max(0, this.ContentWidth - width))
            this.Y := Min(this.Y, Max(0, this.ContentHeight - height))
            if horizontal
                this.SetBar(UiViewport.HorizontalBar, this.ContentWidth, width, this.X)
            if vertical
                this.SetBar(UiViewport.VerticalBar, this.ContentHeight, height, this.Y)
            this.ApplyPlacements()
            for item in this.Visibility {
                if item.Control.Visible != item.Visible
                    item.Control.Visible := item.Visible
            }
            this.Visibility := []
            if IsObject(this.AfterLayout)
                this.AfterLayout.Call()
        } finally {
            try {
                if DllCall("User32\IsWindowVisible", "Ptr", this.Gui.Hwnd)
                    UiLayout.Redraw(this.Gui.Hwnd, true)
            } finally {
                this.Busy := false
            }
        }
        this.ApplyPending()
    }

    ApplyPending() {
        if IsObject(this.PendingSize) {
            size := this.PendingSize
            this.PendingSize := ""
            this.Show(size[1], size[2])
        } else if this.PendingRefresh {
            this.Refresh()
        }
    }

    static OnEnvironmentChanged(wParam, lParam, msg, hwnd) {
        if !this.Views.Has(hwnd)
            return
        view := this.Views[hwnd]
        if view.Shown && !view.Busy {
            UiLayout.Constrain(view.Gui)
            view.Refresh()
        }
    }

    SetBar(bar, content, page, position) {
        info := Buffer(UiViewport.ScrollInfoSize, 0)
        NumPut("UInt", info.Size, "UInt", UiViewport.ScrollRangePagePosition, "Int", 0, "Int", Max(0, content - 1), "UInt", Max(1, page), "Int", position, info)
        DllCall("User32\SetScrollInfo", "Ptr", this.Gui.Hwnd, "Int", bar, "Ptr", info, "Int", true)
    }

    ApplyPlacements() {
        for placement in this.Placements
            UiLayout.ApplyPlacement(placement, this.X, this.Y)
    }

    static OnScroll(wParam, lParam, msg, hwnd) {
        if lParam || !this.Views.Has(hwnd)
            return
        view := this.Views[hwnd]
        if view.Busy
            return 0
        view.Scroll(msg = this.HorizontalScrollMessage, wParam & this.LowWordMask)
        return 0
    }

    Scroll(horizontal, command) {
        bar := horizontal ? UiViewport.HorizontalBar : UiViewport.VerticalBar
        position := horizontal ? this.X : this.Y
        page := horizontal ? this.ClientWidth : this.ClientHeight
        content := horizontal ? this.ContentWidth : this.ContentHeight
        line := UiLayout.Inset
        maximum := Max(0, content - page)
        switch command {
            case UiViewport.ScrollLineBack: position -= line
            case UiViewport.ScrollLineForward: position += line
            case UiViewport.ScrollPageBack: position -= page
            case UiViewport.ScrollPageForward: position += page
            case UiViewport.ScrollStart: position := 0
            case UiViewport.ScrollEnd: position := maximum
            case UiViewport.ScrollThumbPosition, UiViewport.ScrollThumbTrack:
                info := Buffer(UiViewport.ScrollInfoSize, 0)
                NumPut("UInt", info.Size, "UInt", UiViewport.ScrollTrackPosition, info)
                if !DllCall("User32\GetScrollInfo", "Ptr", this.Gui.Hwnd, "Int", bar, "Ptr", info)
                    return
                position := NumGet(info, UiViewport.ScrollTrackPositionOffset, "Int")
            default: return
        }
        position := Max(0, Min(maximum, position))
        newX := horizontal ? position : this.X
        newY := horizontal ? this.Y : position
        if newX = this.X && newY = this.Y
            return
        this.Busy := true
        try {
            this.X := newX
            this.Y := newY
            this.ApplyPlacements()
            this.SetBar(bar, content, page, position)
        } finally {
            try {
                if DllCall("User32\IsWindowVisible", "Ptr", this.Gui.Hwnd)
                    UiLayout.Redraw(this.Gui.Hwnd, true)
            } finally {
                this.Busy := false
            }
        }
        this.ApplyPending()
    }
}

class ColorPalettePicker {
    static SwatchFontSize := 20
    static SwatchFont := "Segoe UI Symbol"
    static SwatchText := "■"

    __New(gui, initialColor) {
        this.Color := Validators.RequireColor(initialColor)
        swatchOptions := "Center " UiLayout.TextVerticalCenterStyle
        gui.SetFont("s" ColorPalettePicker.SwatchFontSize " c" this.Color, ColorPalettePicker.SwatchFont)
        this.Preview := gui.AddText(swatchOptions, ColorPalettePicker.SwatchText)
        gui.SetFont("s" UiLayout.WindowFontSize " c" AppColors.PrimaryText, UiLayout.WindowFont)
        this.PreviewLabel := gui.AddText("Left " UiLayout.TextVerticalCenterStyle, "選択中")
        this.Swatches := []
        colors := ColorUtil.Palette()
        hasInitial := false
        for color in colors {
            if color = this.Color {
                hasInitial := true
                break
            }
        }
        if !hasInitial
            colors.InsertAt(1, this.Color)
        for color in colors {
            gui.SetFont("s" ColorPalettePicker.SwatchFontSize " c" color, ColorPalettePicker.SwatchFont)
            swatch := gui.AddText(swatchOptions, ColorPalettePicker.SwatchText)
            swatch.OnEvent("Click", ObjBindMethod(this, "SelectColor", color))
            this.Swatches.Push(swatch)
        }
        gui.SetFont("s" UiLayout.WindowFontSize " c" AppColors.PrimaryText, UiLayout.WindowFont)
    }

    Metrics() {
        swatch := UiLayout.TextSize(this.Preview, this.Preview.Text)
        label := UiLayout.TextSize(this.PreviewLabel, this.PreviewLabel.Text)
        side := Max(swatch[1], swatch[2])
        return {SwatchSize: side, LabelWidth: label[1], PreviewRowHeight: Max(side, label[2]), MinimumWidth: side + UiLayout.Gap + label[1]}
    }

    PreferredWidth() {
        m := this.Metrics()
        columns := Ceil(Sqrt(this.Swatches.Length))
        return Max(m.MinimumWidth, columns * m.SwatchSize + (columns - 1) * UiLayout.Gap)
    }

    Layout(x, y, width, m, place := true) {
        gap := UiLayout.Gap
        pitch := m.SwatchSize + gap
        columns := Max(1, Min(this.Swatches.Length, Floor((width + gap) / pitch)))
        previewY := y + (m.PreviewRowHeight - m.SwatchSize) // 2
        startY := y + m.PreviewRowHeight + gap
        if place {
            UiLayout.Place(this.Preview, x, previewY, m.SwatchSize, m.SwatchSize)
            UiLayout.Place(this.PreviewLabel, x + pitch, y, m.LabelWidth, m.PreviewRowHeight)
            for index, swatch in this.Swatches {
                column := Mod(index - 1, columns)
                row := (index - 1) // columns
                UiLayout.Place(swatch, x + column * pitch, startY + row * pitch, m.SwatchSize, m.SwatchSize)
            }
        }
        return startY + Ceil(this.Swatches.Length / columns) * pitch - gap
    }

    SelectColor(color, *) {
        this.Color := color
        this.Preview.SetFont("c" color)
    }

    GetColor() {
        return this.Color
    }
}

class EditorLayout {
    __New(gui, rows, buttons, picker, colorLabel) {
        this.Gui := gui
        this.Rows := rows
        this.Buttons := buttons
        this.Picker := picker
        this.ColorLabel := colorLabel
        this.Viewport := UiViewport(gui, ObjBindMethod(this, "Layout"))
    }

    Show() {
        preferred := this.Measure()
        width := 2 * UiLayout.Inset + Max(preferred.Label + UiLayout.Gap + preferred.Field, UiLayout.RowWidth(this.Buttons))
        available := UiLayout.WorkArea(this.Gui)
        width := Min(width, available[1])
        extent := this.Layout(width, 0, false)
        this.Viewport.Show(width, extent[2])
    }

    Measure() {
        label := UiLayout.TextSize(this.ColorLabel, this.ColorLabel.Text)[1]
        field := this.Picker.PreferredWidth()
        for pair in this.Rows {
            label := Max(label, UiLayout.TextSize(pair[1], pair[1].Text)[1])
            field := Max(field, UiLayout.TextSize(pair[2], UiLayout.IntegerSample)[1] + 2 * UiLayout.Gap)
        }
        return {Label: label, Field: field}
    }

    Layout(width, height, place := true) {
        m := this.Measure()
        x := UiLayout.Inset
        y := x
        pickerMetrics := this.Picker.Metrics()
        minimumWidth := 2 * x + Max(m.Label, pickerMetrics.MinimumWidth, UiLayout.RowWidth(this.Buttons))
        width := Max(width, minimumWidth)
        innerWidth := width - 2 * x
        sideBySide := innerWidth >= m.Label + UiLayout.Gap + m.Field
        fieldX := sideBySide ? x + m.Label + UiLayout.Gap : x
        fieldWidth := width - fieldX - x
        for pair in this.Rows {
            labelHeight := UiLayout.TextSize(pair[1], pair[1].Text)[2]
            isDrop := pair[2].Type = "DDL"
            fieldHeight := isDrop ? UiLayout.Height(pair[2]) : UiLayout.EditHeight(pair[2])
            if place
                UiLayout.Place(pair[1], x, y, sideBySide ? m.Label : innerWidth, labelHeight)
            if !sideBySide
                y += labelHeight + UiLayout.CompactGap
            if place {
                if isDrop
                    UiLayout.Place(pair[2], fieldX, y, fieldWidth)
                else
                    UiLayout.Place(pair[2], fieldX, y, fieldWidth, fieldHeight)
            }
            y += (sideBySide ? Max(labelHeight, fieldHeight) : fieldHeight) + UiLayout.Gap
        }
        colorHeight := UiLayout.TextSize(this.ColorLabel, this.ColorLabel.Text)[2]
        colorY := sideBySide ? y + Max(0, (pickerMetrics.PreviewRowHeight - colorHeight) // 2) : y
        if place
            UiLayout.Place(this.ColorLabel, x, colorY, sideBySide ? m.Label : innerWidth, colorHeight)
        if !sideBySide
            y += colorHeight + UiLayout.CompactGap
        y := this.Picker.Layout(fieldX, y, fieldWidth, pickerMetrics, place) + UiLayout.SectionGap
        buttonHeight := UiLayout.RowHeight(this.Buttons)
        height := Max(height, y + buttonHeight + x)
        if place
            UiLayout.PlaceButtons(this.Buttons, width - x, height - x - buttonHeight, buttonHeight)
        return [width, height]
    }
}
class CategoryModel {
    __New(id, name, color := AppColors.CategoryDefault, archived := false, sortOrder := 0) {
        this.Id := id
        this.Name := name
        this.Color := color
        this.Archived := archived ? 1 : 0
        this.SortOrder := sortOrder
    }

    Clone() {
        return CategoryModel(this.Id, this.Name, this.Color, this.Archived, this.SortOrder)
    }
}

class CounterModel {
    __New(id, name, categoryId := "", value := 0, incrementStep := 1, decrementStep := 1, target := "", color := AppColors.CounterDefault, archived := false, sortOrder := 0) {
        this.Id := id
        this.Name := name
        this.CategoryId := categoryId
        this.Value := value
        this.IncrementStep := incrementStep
        this.DecrementStep := decrementStep
        this.Target := target
        this.Color := color
        this.Archived := archived ? 1 : 0
        this.SortOrder := sortOrder
    }

    Clone() {
        return CounterModel(this.Id, this.Name, this.CategoryId, this.Value, this.IncrementStep, this.DecrementStep, this.Target, this.Color, this.Archived, this.SortOrder)
    }
}

class CounterDisplay {
    static TargetValue(counter) {
        return counter.Target = "" ? "" : counter.Target
    }
}

class AppState {
    __New() {
        this.Categories := Map()
        this.Counters := Map()
        this.NextCategoryId := 1
        this.NextCounterId := 1
        this.SelectedCounterId := ""
        this.GlobalHotkeysEnabled := 0
        this.AlwaysOnTopEnabled := 1
    }

    ActiveCounters() {
        rows := []
        for id, counter in this.Counters {
            if !counter.Archived
                rows.Push(counter)
        }
        CollectionUtil.Sort(rows, (a, b) => a.SortOrder = b.SortOrder ? CollectionUtil.CompareNumber(a.Id, b.Id) : CollectionUtil.CompareNumber(a.SortOrder, b.SortOrder))
        return rows
    }

    ActiveCategories() {
        rows := []
        for id, category in this.Categories {
            if !category.Archived
                rows.Push(category)
        }
        CollectionUtil.Sort(rows, (a, b) => a.SortOrder = b.SortOrder ? CollectionUtil.CompareNumber(a.Id, b.Id) : CollectionUtil.CompareNumber(a.SortOrder, b.SortOrder))
        return rows
    }

    CategoryName(categoryId) {
        if categoryId = ""
            return "未分類"
        if !this.Categories.Has(categoryId)
            return "不明なカテゴリ"
        return this.Categories[categoryId].Name
    }

    CategoryColor(categoryId) {
        return categoryId != "" && this.Categories.Has(categoryId) ? this.Categories[categoryId].Color : AppColors.CategoryDefault
    }
}

class PersistenceManager {
    static SnapshotFormatVersion := "2"
    static SettingsFormatVersion := "3"
    static AutosaveDelayMilliseconds := 25

    __New(dataDir) {
        this.DataDir := dataDir
        this.SnapshotPath := dataDir "\snapshot.tsv"
        this.SettingsPath := dataDir "\settings.tsv"
        this.TransactionDir := dataDir "\pending_transaction"
        this.PendingState := ""
        this.SaveScheduled := false
        this.StatusCallback := ""
        DirCreate(this.DataDir)
    }

    SetStatusCallback(callback) {
        this.StatusCallback := callback
    }

    Notify(status, message := "") {
        if IsObject(this.StatusCallback) {
            try this.StatusCallback.Call(status, message)
        }
    }

    LoadState() {
        this.ApplyPendingTransactionIfPresent()
        hadSnapshot := FileExist(this.SnapshotPath) ? true : false
        state := AppState()
        if hadSnapshot
            this.LoadSnapshot(state)
        if FileExist(this.SettingsPath)
            this.LoadSettings(state)
        firstLaunch := !hadSnapshot
        if firstLaunch {
            counterId := state.NextCounterId
            state.NextCounterId := Validators.SafeAdd(state.NextCounterId, 1)
            counter := CounterModel(counterId, "カウンター 1", "", 0, 1, 1, "", AppColors.Black, 0, 1)
            state.Counters[counter.Id] := counter
            state.SelectedCounterId := counter.Id
        }
        if state.SelectedCounterId != "" {
            if !state.Counters.Has(state.SelectedCounterId) || state.Counters[state.SelectedCounterId].Archived
                state.SelectedCounterId := ""
        }
        if state.SelectedCounterId = "" {
            active := state.ActiveCounters()
            if active.Length > 0
                state.SelectedCounterId := active[1].Id
        }
        this.ValidateStateIntegrity(state)
        if firstLaunch {
            this.SaveSnapshot(state)
            this.SaveSettings(state)
        }
        return state
    }

    ValidateStateIntegrity(state) {
        for id, category in state.Categories {
            if id >= state.NextCategoryId
                throw AppError("next_category_id が既存カテゴリID以下です。")
        }
        for id, counter in state.Counters {
            if id >= state.NextCounterId
                throw AppError("next_counter_id が既存カウンターID以下です。")
            if counter.CategoryId != "" && !state.Categories.Has(counter.CategoryId)
                throw AppError("存在しないカテゴリを参照するカウンターがあります。")
        }
    }

    LoadSnapshot(state, path := "") {
        if path = ""
            path := this.SnapshotPath
        content := FileRead(path, "UTF-8")
        seenMeta := false
        for rawLine in StrSplit(content, "`n") {
            line := RTrim(rawLine, "`r")
            if line = ""
                continue
            fields := StrSplit(line, "`t")
            kind := fields[1]
            if !seenMeta && kind != "META"
                throw AppError("snapshot.tsv の先頭有効レコードがMETAではありません。")
            switch kind {
                case "META":
                    if seenMeta || fields.Length != 4 || fields[2] != PersistenceManager.SnapshotFormatVersion
                        throw AppError("snapshot.tsv のMETAレコードが不正です。")
                    seenMeta := true
                    state.NextCounterId := Validators.ParsePositiveInteger(fields[3], "next_counter_id")
                    state.NextCategoryId := Validators.ParsePositiveInteger(fields[4], "next_category_id")
                case "CATEGORY":
                    if fields.Length != 6
                        throw AppError("snapshot.tsv のCATEGORYレコードが不正です。")
                    categoryId := Validators.ParsePositiveInteger(fields[2], "category_id")
                    if state.Categories.Has(categoryId)
                        throw AppError("snapshot.tsv に重複したcategory_idがあります。")
                    category := CategoryModel(
                        categoryId,
                        Validators.RequireName(TextCodec.Decode(fields[3])),
                        Validators.RequireColor(fields[4]),
                        Validators.ParseBoolean(fields[5], "archived"),
                        Validators.ParseNonNegativeInteger(fields[6], "sort_order")
                    )
                    state.Categories[category.Id] := category
                case "COUNTER":
                    if fields.Length != 11
                        throw AppError("snapshot.tsv のCOUNTERレコードが不正です。")
                    categoryId := fields[4] = "" ? "" : Validators.ParsePositiveInteger(fields[4], "category_id")
                    target := fields[8] = "" ? "" : Validators.ParseInteger(fields[8], "target")
                    counterId := Validators.ParsePositiveInteger(fields[2], "counter_id")
                    if state.Counters.Has(counterId)
                        throw AppError("snapshot.tsv に重複したcounter_idがあります。")
                    counter := CounterModel(
                        counterId,
                        Validators.RequireName(TextCodec.Decode(fields[3])),
                        categoryId,
                        Validators.ParseInteger(fields[5], "value"),
                        Validators.ParsePositiveInteger(fields[6], "increment_step"),
                        Validators.ParsePositiveInteger(fields[7], "decrement_step"),
                        target,
                        Validators.RequireColor(fields[9]),
                        Validators.ParseBoolean(fields[10], "archived"),
                        Validators.ParseNonNegativeInteger(fields[11], "sort_order")
                    )
                    state.Counters[counter.Id] := counter
                default:
                    throw AppError("snapshot.tsv に未知のレコード種別があります。")
            }
        }
        if !seenMeta
            throw AppError("snapshot.tsv にMETAレコードがありません。")
    }

    LoadSettings(state, path := "") {
        if path = ""
            path := this.SettingsPath
        content := FileRead(path, "UTF-8")
        values := Map()
        for rawLine in StrSplit(content, "`n") {
            line := RTrim(rawLine, "`r")
            if line = ""
                continue
            fields := StrSplit(line, "`t")
            if fields.Length != 2
                throw AppError("settings.tsv のレコードが不正です。")
            key := fields[1]
            if values.Has(key)
                throw AppError("settings.tsv に重複した設定キーがあります。")
            values[key] := fields[2]
        }
        if !values.Has("format_version")
            throw AppError("settings.tsv に必要な設定キーがありません。")
        formatVersion := values["format_version"]
        if formatVersion != PersistenceManager.SettingsFormatVersion
            throw AppError("settings.tsv の形式バージョンを解釈できません。")
        required := ["format_version", "selected_counter_id", "global_hotkeys_enabled", "always_on_top_enabled"]
        for key in required {
            if !values.Has(key)
                throw AppError("settings.tsv に必要な設定キーがありません。")
        }
        if values.Count != required.Length
            throw AppError("settings.tsv に未知の設定キーがあります。")
        state.SelectedCounterId := values["selected_counter_id"] = "" ? "" : Validators.ParsePositiveInteger(values["selected_counter_id"], "selected_counter_id")
        state.GlobalHotkeysEnabled := Validators.ParseBoolean(values["global_hotkeys_enabled"], "global_hotkeys_enabled")
        state.AlwaysOnTopEnabled := Validators.ParseBoolean(values["always_on_top_enabled"], "always_on_top_enabled")
    }

    RequestSnapshotSave(state) {
        this.PendingState := state
        this.Notify("unsaved", "未保存の変更があります。")
        if this.SaveScheduled
            return
        try {
            SetTimer(ObjBindMethod(this, "FlushPendingSnapshot"), -PersistenceManager.AutosaveDelayMilliseconds)
            this.SaveScheduled := true
        } catch as err {
            this.SaveScheduled := false
            this.Notify("error", "自動保存の予約エラー: " err.Message)
        }
    }

    FlushPendingSnapshot(*) {
        Critical
        state := this.PendingState
        this.SaveScheduled := false
        if !IsObject(state) {
            Critical "Off"
            this.Notify("saved", "保存済み")
            return true
        }
        try {
            this.SaveSnapshot(state)
            this.PendingState := ""
            Critical "Off"
            this.Notify("saved", "保存済み")
            return true
        } catch as err {
            this.PendingState := state
            Critical "Off"
            this.Notify("error", "永続化エラー: " err.Message)
            return false
        }
    }

    SaveSnapshot(state) {
        this.AtomicWrite(this.SnapshotPath, this.BuildSnapshot(state))
    }

    BuildSnapshot(state) {
        content := "META`t" PersistenceManager.SnapshotFormatVersion "`t" state.NextCounterId "`t" state.NextCategoryId "`r`n"
        categories := []
        for id, category in state.Categories
            categories.Push(category)
        CollectionUtil.Sort(categories, (a, b) => CollectionUtil.CompareNumber(a.Id, b.Id))
        for category in categories
            content .= "CATEGORY`t" category.Id "`t" TextCodec.Encode(category.Name) "`t" category.Color "`t" category.Archived "`t" category.SortOrder "`r`n"
        counters := []
        for id, counter in state.Counters
            counters.Push(counter)
        CollectionUtil.Sort(counters, (a, b) => CollectionUtil.CompareNumber(a.Id, b.Id))
        for counter in counters
            content .= "COUNTER`t" counter.Id "`t" TextCodec.Encode(counter.Name) "`t" counter.CategoryId "`t" counter.Value "`t" counter.IncrementStep "`t" counter.DecrementStep "`t" counter.Target "`t" counter.Color "`t" counter.Archived "`t" counter.SortOrder "`r`n"
        return content
    }

    BuildSettings(state) {
        content := "format_version`t" PersistenceManager.SettingsFormatVersion "`r`n"
        content .= "selected_counter_id`t" state.SelectedCounterId "`r`n"
        content .= "global_hotkeys_enabled`t" state.GlobalHotkeysEnabled "`r`n"
        content .= "always_on_top_enabled`t" state.AlwaysOnTopEnabled "`r`n"
        return content
    }

    SaveSettings(state) {
        this.AtomicWrite(this.SettingsPath, this.BuildSettings(state))
    }

    AtomicWrite(path, content) {
        tempPath := path ".tmp"
        if FileExist(tempPath)
            FileDelete(tempPath)
        file := ""
        try {
            file := FileOpen(tempPath, "w", "UTF-8-RAW")
            written := file.Write(content)
            file.Close()
            file := ""
            expectedBytes := StrPut(content, "UTF-8") - 1
            if written != expectedBytes
                throw AppError(path " の書込みバイト数が一致しません。")
            FileMove(tempPath, path, 1)
        } catch as err {
            if IsObject(file)
                try file.Close()
            if FileExist(tempPath)
                try FileDelete(tempPath)
            throw err
        }
    }

    ValidateFileSet(folder) {
        snapshotPath := folder "\snapshot.tsv"
        settingsPath := folder "\settings.tsv"
        if !FileExist(snapshotPath) || !FileExist(settingsPath)
            throw AppError("状態ファイルセットが不足しています。")
        state := AppState()
        this.LoadSnapshot(state, snapshotPath)
        this.LoadSettings(state, settingsPath)
        if state.SelectedCounterId != "" {
            if !state.Counters.Has(state.SelectedCounterId) || state.Counters[state.SelectedCounterId].Archived
                state.SelectedCounterId := ""
        }
        this.ValidateStateIntegrity(state)
        return true
    }

    StageStateReplacement(snapshotContent, settingsContent) {
        staging := this.DataDir "\replacement_staging"
        if DirExist(staging)
            DirDelete(staging, true)
        DirCreate(staging)
        this.AtomicWrite(staging "\snapshot.tsv", snapshotContent)
        this.AtomicWrite(staging "\settings.tsv", settingsContent)
        this.PrepareTransaction(staging "\snapshot.tsv", staging "\settings.tsv")
        DirDelete(staging, true)
    }

    PrepareTransaction(snapshotSource, settingsSource) {
        if DirExist(this.TransactionDir)
            DirDelete(this.TransactionDir, true)
        DirCreate(this.TransactionDir)
        FileCopy(snapshotSource, this.TransactionDir "\snapshot.tsv")
        FileCopy(settingsSource, this.TransactionDir "\settings.tsv")
        this.ValidateFileSet(this.TransactionDir)
        this.AtomicWrite(this.TransactionDir "\READY", "1`r`n")
    }

    ApplyPendingTransactionIfPresent() {
        ready := this.TransactionDir "\READY"
        if !FileExist(ready)
            return
        required := ["snapshot.tsv", "settings.tsv"]
        for name in required {
            if !FileExist(this.TransactionDir "\" name)
                throw AppError("保留トランザクションが不完全です。")
        }
        this.ValidateFileSet(this.TransactionDir)
        for name in required {
            source := this.TransactionDir "\" name
            target := this.DataDir "\" name
            content := FileRead(source, "UTF-8")
            this.AtomicWrite(target, content)
        }
        DirDelete(this.TransactionDir, true)
    }
}

class CounterService {
    __New(state, persistence) {
        this.State := state
        this.Persistence := persistence
        this.MutationsBlocked := false
    }

    EnsureMutable() {
        if this.MutationsBlocked
            throw AppError("データ置換処理中のため変更できません。")
    }

    RequestCurrentStateSave() {
        this.Persistence.RequestSnapshotSave(this.State)
    }

    Increment(counterId) {
        this.ApplyDelta(counterId, this.GetCounter(counterId).IncrementStep)
    }

    Decrement(counterId) {
        this.ApplyDelta(counterId, -this.GetCounter(counterId).DecrementStep)
    }

    ApplyDelta(counterId, delta) {
        this.EnsureMutable()
        Critical
        try {
            counter := this.GetCounter(counterId)
            if counter.Archived
                throw AppError("アーカイブ済みカウンターは変更できません。")
            counter.Value := Validators.SafeAdd(counter.Value, delta)
            this.RequestCurrentStateSave()
        } finally {
            Critical "Off"
        }
    }

    Reset(counterId) {
        this.EnsureMutable()
        Critical
        try {
            counter := this.GetCounter(counterId)
            if counter.Archived
                throw AppError("アーカイブ済みカウンターの値は変更できません。")
            counter.Value := 0
            this.RequestCurrentStateSave()
        } finally {
            Critical "Off"
        }
    }

    SetValue(counterId, value) {
        this.EnsureMutable()
        value := Validators.ParseInteger(value, "カウント値")
        Critical
        try {
            counter := this.GetCounter(counterId)
            if counter.Archived
                throw AppError("アーカイブ済みカウンターの値は変更できません。")
            counter.Value := value
            this.RequestCurrentStateSave()
        } finally {
            Critical "Off"
        }
    }

    CreateCounter(name, categoryId, incrementStep, decrementStep, target, color) {
        this.EnsureMutable()
        Critical
        try {
            name := Validators.RequireName(name)
            incrementStep := Validators.ParsePositiveInteger(incrementStep, "加算幅")
            decrementStep := Validators.ParsePositiveInteger(decrementStep, "減算幅")
            target := target = "" ? "" : Validators.ParseInteger(target, "目標値")
            color := Validators.RequireColor(color)
            this.ValidateCategory(categoryId)
            id := this.State.NextCounterId
            nextCounterId := Validators.SafeAdd(this.State.NextCounterId, 1)
            sortOrder := Validators.SafeAdd(this.MaxCounterSortOrder(), 1)
            counter := CounterModel(id, name, categoryId, 0, incrementStep, decrementStep, target, color, 0, sortOrder)
            this.State.NextCounterId := nextCounterId
            this.State.Counters[id] := counter
            this.RequestCurrentStateSave()
            return counter
        } finally {
            Critical "Off"
        }
    }

    UpdateCounter(id, name, categoryId, incrementStep, decrementStep, target, color) {
        this.EnsureMutable()
        Critical
        try {
            counter := this.GetCounter(id)
            newName := Validators.RequireName(name)
            newIncrementStep := Validators.ParsePositiveInteger(incrementStep, "加算幅")
            newDecrementStep := Validators.ParsePositiveInteger(decrementStep, "減算幅")
            newTarget := target = "" ? "" : Validators.ParseInteger(target, "目標値")
            newColor := Validators.RequireColor(color)
            this.ValidateCategory(categoryId, counter.CategoryId)
            counter.Name := newName
            counter.CategoryId := categoryId
            counter.IncrementStep := newIncrementStep
            counter.DecrementStep := newDecrementStep
            counter.Target := newTarget
            counter.Color := newColor
            this.RequestCurrentStateSave()
            return counter
        } finally {
            Critical "Off"
        }
    }

    ArchiveCounter(id) {
        this.EnsureMutable()
        Critical
        try {
            counter := this.GetCounter(id)
            if counter.Archived
                return
            counter.Archived := 1
            if this.State.SelectedCounterId = id
                this.State.SelectedCounterId := ""
            this.RequestCurrentStateSave()
        } finally {
            Critical "Off"
        }
    }

    RestoreCounter(id) {
        this.EnsureMutable()
        Critical
        try {
            counter := this.GetCounter(id)
            if !counter.Archived
                return
            counter.Archived := 0
            this.RequestCurrentStateSave()
        } finally {
            Critical "Off"
        }
    }

    CreateCategory(name, color) {
        this.EnsureMutable()
        Critical
        try {
            name := Validators.RequireName(name)
            color := Validators.RequireColor(color)
            id := this.State.NextCategoryId
            nextCategoryId := Validators.SafeAdd(this.State.NextCategoryId, 1)
            sortOrder := Validators.SafeAdd(this.MaxCategorySortOrder(), 1)
            category := CategoryModel(id, name, color, 0, sortOrder)
            this.State.NextCategoryId := nextCategoryId
            this.State.Categories[id] := category
            this.RequestCurrentStateSave()
            return category
        } finally {
            Critical "Off"
        }
    }

    UpdateCategory(id, name, color) {
        this.EnsureMutable()
        Critical
        try {
            category := this.GetCategory(id)
            newName := Validators.RequireName(name)
            newColor := Validators.RequireColor(color)
            category.Name := newName
            category.Color := newColor
            this.RequestCurrentStateSave()
            return category
        } finally {
            Critical "Off"
        }
    }

    ArchiveCategory(id) {
        this.EnsureMutable()
        Critical
        try {
            category := this.GetCategory(id)
            if category.Archived
                return
            category.Archived := 1
            this.RequestCurrentStateSave()
        } finally {
            Critical "Off"
        }
    }

    RestoreCategory(id) {
        this.EnsureMutable()
        Critical
        try {
            category := this.GetCategory(id)
            if !category.Archived
                return
            category.Archived := 0
            this.RequestCurrentStateSave()
        } finally {
            Critical "Off"
        }
    }

    GetCounter(id) {
        if id = "" || !this.State.Counters.Has(id)
            throw AppError("対象カウンターが存在しません。")
        return this.State.Counters[id]
    }

    GetCategory(id) {
        if id = "" || !this.State.Categories.Has(id)
            throw AppError("対象カテゴリが存在しません。")
        return this.State.Categories[id]
    }

    ValidateCategory(id, allowedArchivedId := "") {
        if id = ""
            return
        category := this.GetCategory(id)
        if category.Archived && id != allowedArchivedId
            throw AppError("アーカイブ済みカテゴリは新たに指定できません。")
    }

    MaxCounterSortOrder() {
        maxValue := 0
        for id, counter in this.State.Counters {
            if counter.SortOrder > maxValue
                maxValue := counter.SortOrder
        }
        return maxValue
    }

    MaxCategorySortOrder() {
        maxValue := 0
        for id, category in this.State.Categories {
            if category.SortOrder > maxValue
                maxValue := category.SortOrder
        }
        return maxValue
    }
}

class MainWindow {
    static CounterListNameSubItem := 0
    static CounterListValueSubItem := 1
    static CounterListTargetSubItem := 2
    static CounterListIdColumn := 4
    static MouseDownMessage := 0x0201
    static MouseDoubleClickMessage := 0x0203
    __New(app) {
        this.App := app
        this.State := app.State
        this.Service := app.Service
        this.InputQueue := []
        this.InputDispatchActive := false
        this.CompactMode := false
        this.Shown := false
        this.RefreshingList := false
        this.LastLayoutSignature := ""
        this.CategoryTextColor := ""
        this.NameTextColor := ""
        this.Gui := this.App.CreateGui("Tally Counter")
        UiLayout.Configure(this.Gui)
        this.Gui.OnEvent("Close", (*) => this.App.Exit())
        this.CreateMenus()
        this.CounterListHeader := this.Gui.AddText("c" AppColors.InactiveText, "カウンター一覧")
        this.CounterGroups := Map()
        this.CounterList := this.Gui.AddListView("-Multi", ["名称", "値", "目標", ""])
        this.CounterList.OnEvent("ItemSelect", ObjBindMethod(this, "OnCounterSelected"))
        this.CounterList.OnNotify(ListViewCustomDraw.NotificationCode, ObjBindMethod(this, "OnCounterListCustomDraw"))
        UiLayout.FitColumns(this.CounterList, MainWindow.CounterListIdColumn - 1)
        this.AddButton := this.Gui.AddButton(, "＋ 追加")
        this.AddButton.OnEvent("Click", (*) => this.App.OpenCounterEditor("", this.Gui))
        this.CounterDrop := this.Gui.AddDropDownList(, ["カウンターを選択してください"])
        this.CounterDrop.OnEvent("Change", ObjBindMethod(this, "OnDropSelected"))
        this.CounterDrop.Visible := false
        this.DropIds := []
        displayTextOptions := "-Tabstop " UiLayout.TextNoPrefixStyle " " UiLayout.TextEditControlStyle
        this.SelectedCategory := this.Gui.AddText(displayTextOptions " Background" AppColors.WindowBackground)
        this.Gui.SetFont("s" UiLayout.NameFontSize " w" UiLayout.NameWeight, UiLayout.WindowFont)
        this.SelectedName := this.Gui.AddText(displayTextOptions " Background" AppColors.WindowBackground)
        this.Gui.SetFont("s" UiLayout.WindowFontSize " w" UiLayout.RegularWeight, UiLayout.WindowFont)
        this.ActionsButton := this.Gui.AddButton(, "…")
        this.ActionsButton.OnEvent("Click", (*) => this.ActionsMenu.Show())
        this.Gui.SetFont("s" UiLayout.CompactCountFontSize " w" UiLayout.CountWeight " c" AppColors.PrimaryText, UiLayout.WindowFont)
        this.CountText := this.Gui.AddText("Center " UiLayout.TextVerticalCenterStyle " Background" AppColors.ContentBackground, "0")
        this.CountFontSize := UiLayout.CompactCountFontSize
        this.Gui.SetFont("s" UiLayout.WindowFontSize " w" UiLayout.RegularWeight " c" AppColors.PrimaryText, UiLayout.WindowFont)
        this.TargetText := this.Gui.AddText(displayTextOptions " Background" AppColors.ContentBackground, "目標: なし")
        this.HasTarget := false
        this.TargetProgress := this.Gui.AddProgress("Range0-100 -Theme c" AppColors.PrimaryAction " Smooth", 0)
        this.TargetProgress.Visible := false
        buttonOptions := "r2 " UiLayout.ButtonMultilineStyle " " UiLayout.ButtonNotifyStyle
        this.IncrementButton := this.Gui.AddButton(buttonOptions " Default", "加算`n+1")
        this.MinusButton := this.Gui.AddButton(buttonOptions, "減算`n−1")
        this.IncrementButton.OnNotify(ListViewCustomDraw.NotificationCode, ObjBindMethod(PrimaryButtonDraw, "Draw"))
        this.IncrementButton.OnEvent("Click", (*) => this.IncrementSelected())
        this.MinusButton.OnEvent("Click", (*) => this.DecrementSelected())
        this.HotkeyText := this.Gui.AddText(displayTextOptions " Center c" AppColors.InactiveText " Background" AppColors.WindowBackground, "Space：加算　−：減算")
        this.StatusText := this.Gui.AddText(displayTextOptions " c" AppColors.ErrorText " Background" AppColors.WindowBackground)
        this.StatusText.Visible := false
        this.Viewport := UiViewport(this.Gui, ObjBindMethod(this, "Layout"), ObjBindMethod(this, "UpdateCountFont"))
        OnMessage(MainWindow.MouseDownMessage, ObjBindMethod(this, "OnMouseInput"), 255)
        OnMessage(MainWindow.MouseDoubleClickMessage, ObjBindMethod(this, "OnMouseInput"), 255)
        this.RegisterLocalHotkeys()
        this.RefreshList()
    }

    CreateMenus() {
        this.ActionsMenu := Menu()
        this.ActionsMenu.Add("リセット", ObjBindMethod(this, "OnReset"))
        this.ActionsMenu.Add("値を設定", ObjBindMethod(this, "OnSetValue"))
        counterMenu := Menu()
        counterMenu.Add("追加", (*) => this.App.OpenCounterEditor("", this.Gui))
        manageMenu := Menu()
        manageMenu.Add("管理を開く", (*) => this.App.OpenManager(this.Gui))
        this.ViewMenu := Menu()
        this.ViewMenu.Add("通常表示", ObjBindMethod(this, "ExitCompactMode"))
        this.ViewMenu.Add("小画面", ObjBindMethod(this, "EnterCompactMode"))
        this.ViewMenu.Check("通常表示")
        settingsMenu := Menu()
        settingsMenu.Add("設定を開く", (*) => this.App.OpenSettings(this.Gui))
        bar := MenuBar()
        bar.Add("カウンター", counterMenu)
        bar.Add("管理", manageMenu)
        bar.Add("表示", this.ViewMenu)
        bar.Add("設定", settingsMenu)
        this.Gui.MenuBar := bar
    }

    Show() {
        this.Shown := true
        this.ShowPreferred()
    }

    ShowPreferred() {
        m := this.Measure()
        width := 2 * UiLayout.Inset + m.DetailWidth
        if this.CompactMode
            width += UiLayout.CompactExtraWidth
        else
            width += m.ListWidth + UiLayout.SectionGap
        available := UiLayout.WorkArea(this.Gui)
        width := Min(width, available[1])
        extent := this.Layout(width, 0, false, true)
        height := extent[2]
        if this.CompactMode
            height += UiLayout.CompactExtraHeight
        this.Viewport.Show(width, height)
    }

    Relayout() {
        if this.Shown
            this.Viewport.Refresh()
    }

    Measure() {
        increment := UiLayout.ButtonSize(this.IncrementButton)
        decrement := UiLayout.ButtonSize(this.MinusButton)
        action := UiLayout.ButtonSize(this.ActionsButton)
        category := UiLayout.TextSize(this.SelectedCategory, this.SelectedCategory.Text)
        name := UiLayout.TextSize(this.SelectedName, this.SelectedName.Text)
        count := UiLayout.TextSize(this.CountText, this.CountText.Text, UiLayout.WindowFontSize)
        target := UiLayout.TextSize(this.TargetText, this.TargetText.Text)
        hotkey := UiLayout.TextSize(this.HotkeyText, this.HotkeyText.Text)
        buttonWidth := Max(increment[1], decrement[1])
        buttonHeight := Max(increment[2], decrement[2])
        minimumTitleWidth := UiLayout.TextSize(this.SelectedName, "国")[1] + 2 * UiLayout.CompactGap
        minimumDetailWidth := Max(2 * buttonWidth + UiLayout.Gap, count[1] + 2 * UiLayout.Gap, action[1] + UiLayout.Gap + minimumTitleWidth)
        detailWidth := Max(minimumDetailWidth, target[1] + 2 * UiLayout.Gap, hotkey[1], category[1] + 2 * UiLayout.CompactGap, name[1] + action[1] + 2 * UiLayout.Gap)
        detailWidth := Max(detailWidth, UiLayout.TextSize(this.CountText, this.CountText.Text, this.CompactMode ? UiLayout.CompactCountFontSize : UiLayout.PreferredCountFontSize)[1] + 2 * UiLayout.Gap)
        m := {DetailWidth: detailWidth, MinimumDetailWidth: minimumDetailWidth, CountHeight: count[2] + 2 * UiLayout.Gap, ButtonHeight: buttonHeight, ActionWidth: action[1], ActionHeight: action[2], ProgressHeight: this.HasTarget ? UiLayout.TextSize(this.TargetText, "国")[2] : 0}
        if !this.CompactMode {
            listHeader := UiLayout.TextSize(this.CounterListHeader, this.CounterListHeader.Text)
            add := UiLayout.ButtonSize(this.AddButton)
            groupWidth := 0
            for id, group in this.CounterGroups
                groupWidth := Max(groupWidth, UiLayout.ToLogical(UiLayout.ListTextWidthPixels(this.CounterList, group.Name)))
            m.ListMinimumWidth := Max(UiLayout.ListHeaderWidth(this.CounterList, MainWindow.CounterListIdColumn - 1), groupWidth + 2 * UiLayout.Gap, listHeader[1], add[1])
            m.ListWidth := Max(UiLayout.ListContentWidth(this.CounterList, MainWindow.CounterListIdColumn - 1), m.ListMinimumWidth)
            m.ListHeaderHeight := listHeader[2]
            m.AddWidth := add[1]
            m.AddHeight := add[2]
            m.DropHeight := UiLayout.Height(this.CounterDrop)
        }
        return m
    }

    Layout(width, height, place := true, preferred := false, forceNarrow := false) {
        m := this.Measure()
        inset := UiLayout.Inset
        gap := UiLayout.Gap
        wideMinimum := this.CompactMode ? 0 : 2 * inset + m.ListMinimumWidth + UiLayout.SectionGap + m.MinimumDetailWidth
        wide := !this.CompactMode && !forceNarrow && width >= wideMinimum
        narrow := !this.CompactMode && !wide
        width := Max(width, 2 * inset + m.MinimumDetailWidth)
        x := inset
        right := width - inset
        listWidth := wide ? Min(m.ListWidth, Max(m.ListMinimumWidth, width - 2 * inset - UiLayout.SectionGap - m.DetailWidth)) : 0
        if wide
            x += listWidth + UiLayout.SectionGap
        detailWidth := right - x
        y := inset
        nameHeight := Max(UiLayout.DisplayTextHeight(this.SelectedName, detailWidth - m.ActionWidth - gap), m.ActionHeight)
        countHeight := m.CountHeight
        if preferred
            countHeight := UiLayout.TextSize(this.CountText, this.CountText.Text, this.CompactMode ? UiLayout.CompactCountFontSize : UiLayout.PreferredCountFontSize)[2] + 2 * gap
        hotkeyHeight := UiLayout.DisplayTextHeight(this.HotkeyText, detailWidth)
        targetHeight := UiLayout.DisplayTextHeight(this.TargetText, detailWidth)
        statusHeight := this.StatusText.Visible ? UiLayout.DisplayTextHeight(this.StatusText, width - 2 * inset) : 0
        categoryHeight := this.SelectedCategory.Text = "" ? 0 : UiLayout.DisplayTextHeight(this.SelectedCategory, detailWidth)
        if narrow
            y += m.DropHeight + UiLayout.SectionGap
        if categoryHeight
            y += categoryHeight + UiLayout.CompactGap
        y += nameHeight + gap
        detailHeight := y + countHeight + gap + targetHeight + gap + m.ButtonHeight + gap + hotkeyHeight + inset
        if this.HasTarget
            detailHeight += m.ProgressHeight + UiLayout.CompactGap
        listHeight := 0
        if wide {
            rowCount := preferred ? Max(1, this.CounterList.GetCount()) : 1
            groupHeight := 0
            for id, group in this.CounterGroups {
                headerHeight := ListViewGroups.HeaderHeight(this.CounterList, id, group.Name)
                groupHeight := preferred ? groupHeight + headerHeight : Max(groupHeight, headerHeight)
            }
            listHeight := 2 * inset + m.ListHeaderHeight + gap + UiLayout.ListMinimumHeight(this.CounterList, rowCount) + groupHeight + gap + m.AddHeight
            if preferred
                listHeight := Min(listHeight, UiLayout.WorkArea(this.Gui)[2])
        }
        if statusHeight {
            detailHeight += statusHeight + gap
            listHeight += statusHeight + gap
        }
        requiredHeight := Max(detailHeight, listHeight)
        if wide && !preferred && requiredHeight > height {
            narrowExtent := this.Layout(width, height, false, preferred, true)
            if narrowExtent[1] <= width && narrowExtent[2] <= height
                return place ? this.Layout(width, height, true, preferred, true) : narrowExtent
        }
        height := Max(height, requiredHeight)
        if !place
            return [width, height]
        UiLayout.PlaceVisibility(this.CounterListHeader, wide)
        UiLayout.PlaceVisibility(this.CounterList, wide)
        UiLayout.PlaceVisibility(this.AddButton, wide)
        UiLayout.PlaceVisibility(this.CounterDrop, narrow)
        UiLayout.PlaceVisibility(this.SelectedCategory, categoryHeight > 0)
        bottom := height - inset
        if statusHeight {
            bottom -= statusHeight
            UiLayout.Place(this.StatusText, inset, bottom, width - 2 * inset, statusHeight)
            bottom -= gap
        }
        if wide {
            UiLayout.Place(this.CounterListHeader, inset, inset, listWidth, m.ListHeaderHeight)
            listY := inset + m.ListHeaderHeight + gap
            UiLayout.Place(this.AddButton, inset, bottom - m.AddHeight, m.AddWidth, m.AddHeight)
            UiLayout.Place(this.CounterList, inset, listY, listWidth, bottom - m.AddHeight - gap - listY)
        }
        y := inset
        if narrow {
            UiLayout.Place(this.CounterDrop, x, y, detailWidth)
            y += m.DropHeight + UiLayout.SectionGap
        }
        if categoryHeight {
            UiLayout.Place(this.SelectedCategory, x, y, detailWidth, categoryHeight)
            y += categoryHeight + UiLayout.CompactGap
        }
        UiLayout.Place(this.SelectedName, x, y, detailWidth - m.ActionWidth - gap, nameHeight)
        UiLayout.Place(this.ActionsButton, right - m.ActionWidth, y, m.ActionWidth, nameHeight)
        y += nameHeight + gap
        UiLayout.Place(this.HotkeyText, x, bottom - hotkeyHeight, detailWidth, hotkeyHeight)
        bottom -= hotkeyHeight + gap
        buttonY := bottom - m.ButtonHeight
        buttonWidth := Floor((detailWidth - gap) / 2)
        buttonX := x + Floor((detailWidth - 2 * buttonWidth - gap) / 2)
        UiLayout.Place(this.IncrementButton, buttonX, buttonY, buttonWidth, m.ButtonHeight)
        UiLayout.Place(this.MinusButton, buttonX + buttonWidth + gap, buttonY, buttonWidth, m.ButtonHeight)
        bottom := buttonY - gap
        UiLayout.PlaceVisibility(this.TargetProgress, this.HasTarget)
        if this.HasTarget {
            bottom -= m.ProgressHeight
            UiLayout.Place(this.TargetProgress, x, bottom, detailWidth, m.ProgressHeight)
            bottom -= UiLayout.CompactGap
        }
        bottom -= targetHeight
        UiLayout.Place(this.TargetText, x, bottom, detailWidth, targetHeight)
        bottom -= gap
        UiLayout.Place(this.CountText, x, y, detailWidth, bottom - y)
        return [width, height]
    }

    UpdateCountFont() {
        this.CountText.GetPos(, , &width, &height)
        width -= 2 * UiLayout.Gap
        height -= 2 * UiLayout.Gap
        text := this.CountText.Text
        current := UiLayout.TextSize(this.CountText, text)
        signature := width "|" height "|" current[1] "|" current[2] "|" this.CountFontSize
        if this.HasOwnProp("CountFontLayout") && this.CountFontLayout = signature
            return
        low := UiLayout.WindowFontSize
        high := Max(low, Ceil(height * UiLayout.PointsPerInch / UiLayout.StandardDpi))
        while low < high {
            size := (low + high + 1) // 2
            extent := UiLayout.TextSize(this.CountText, text, size)
            if extent[1] <= width && extent[2] <= height
                low := size
            else
                high := size - 1
        }
        if low != this.CountFontSize {
            this.CountText.SetFont("s" low " w" UiLayout.CountWeight)
            this.CountFontSize := low
            current := UiLayout.TextSize(this.CountText, text)
        }
        while (current[1] > width || current[2] > height) && this.CountFontSize > UiLayout.WindowFontSize {
            this.CountFontSize -= 1
            this.CountText.SetFont("s" this.CountFontSize " w" UiLayout.CountWeight)
            current := UiLayout.TextSize(this.CountText, text)
        }
        this.CountFontLayout := width "|" height "|" current[1] "|" current[2] "|" this.CountFontSize
    }

    EnterCompactMode(*) {
        if this.CompactMode
            return
        this.Gui.GetClientPos(, , &width, &height)
        this.NormalSize := [width, height]
        this.CompactMode := true
        this.ViewMenu.Uncheck("通常表示")
        this.ViewMenu.Check("小画面")
        this.Gui.Restore()
        this.ShowPreferred()
    }

    ExitCompactMode(*) {
        if !this.CompactMode
            return
        this.CompactMode := false
        this.ViewMenu.Uncheck("小画面")
        this.ViewMenu.Check("通常表示")
        this.Gui.Restore()
        this.Viewport.Show(this.NormalSize[1], this.NormalSize[2])
    }

    OnSetValue(*) {
        id := this.State.SelectedCounterId
        if this.App.MaintenanceMode || id = ""
            return
        this.App.SetCounterValue(id, this.Gui)
    }

    OnDropSelected(*) {
        if this.RefreshingList || this.App.MaintenanceMode || !this.CounterDrop.Value
            return
        this.SelectCounter(this.DropIds[this.CounterDrop.Value])
    }

    SelectCounter(id) {
        if id = "" || !this.State.Counters.Has(id) || this.State.Counters[id].Archived
            return
        if this.State.SelectedCounterId = id
            return
        this.State.SelectedCounterId := id
        this.SyncSelection()
        this.App.SaveSettingsSafely()
        this.RefreshSelected()
    }

    SyncSelection() {
        id := this.State.SelectedCounterId
        row := id = "" ? 0 : this.FindCounterListRow(id)
        if row > 0
            this.CounterList.Modify(row, "Select Focus Vis")
        for index, counterId in this.DropIds {
            if counterId = id {
                this.CounterDrop.Choose(index)
                return
            }
        }
        this.CounterDrop.Choose(0)
    }

    RegisterLocalHotkeys() {
        HotIfWinActive("ahk_id " this.Gui.Hwnd)
        Hotkey("Space", ObjBindMethod(this, "OnIncrementHotkey"), "On T255")
        Hotkey("NumpadAdd", ObjBindMethod(this, "OnIncrementHotkey"), "On T255")
        Hotkey("+=", ObjBindMethod(this, "OnIncrementHotkey"), "On T255")
        Hotkey("NumpadSub", ObjBindMethod(this, "OnDecrementHotkey"), "On T255")
        Hotkey("-", ObjBindMethod(this, "OnDecrementHotkey"), "On T255")
        HotIfWinActive()
    }

    OnMouseInput(wParam, lParam, msg, hwnd) {
        if this.App.MaintenanceMode
            return
        if hwnd = this.IncrementButton.Hwnd
            operation := "increment"
        else if hwnd = this.MinusButton.Hwnd
            operation := "decrement"
        else
            return
        if hwnd = this.IncrementButton.Hwnd
            this.IncrementButton.Focus()
        else
            this.MinusButton.Focus()
        this.QueueInput(this.State.SelectedCounterId, operation)
        return 0
    }

    QueueInput(counterId, operation) {
        if this.App.MaintenanceMode || counterId = ""
            return false
        this.InputQueue.Push([counterId, operation])
        this.DispatchInputQueue()
        return true
    }

    DispatchInputQueue() {
        if this.InputDispatchActive
            return
        this.InputDispatchActive := true
        try {
            while this.InputQueue.Length > 0 {
                input := this.InputQueue.RemoveAt(1)
                if !this.ApplyQueuedInput(input[1], input[2]) {
                    this.InputQueue := []
                    break
                }
            }
        } finally {
            this.InputDispatchActive := false
        }
        if this.InputQueue.Length > 0
            this.DispatchInputQueue()
    }

    ApplyQueuedInput(counterId, operation) {
        if operation = "increment"
            return this.IncrementCounter(counterId)
        if operation = "decrement"
            return this.DecrementCounter(counterId)
        return false
    }

    OnIncrementHotkey(*) {
        this.IncrementSelected()
    }

    OnDecrementHotkey(*) {
        this.DecrementSelected()
    }

    IncrementSelected() {
        return this.QueueInput(this.State.SelectedCounterId, "increment")
    }

    DecrementSelected() {
        return this.QueueInput(this.State.SelectedCounterId, "decrement")
    }

    IncrementCounter(id) {
        if this.App.MaintenanceMode || id = ""
            return false
        try {
            this.Service.Increment(id)
            if this.State.SelectedCounterId = id
                this.RefreshSelected()
            this.RefreshListValue(id)
            return true
        } catch as err {
            this.ShowError(err)
            return false
        }
    }

    DecrementCounter(id) {
        if this.App.MaintenanceMode || id = ""
            return false
        try {
            this.Service.Decrement(id)
            if this.State.SelectedCounterId = id
                this.RefreshSelected()
            this.RefreshListValue(id)
            return true
        } catch as err {
            this.ShowError(err)
            return false
        }
    }

    OnReset(*) {
        if this.App.MaintenanceMode
            return
        id := this.State.SelectedCounterId
        if id = ""
            return
        counter := this.State.Counters[id]
        result := this.App.ShowMessage(this.Gui, "「" counter.Name "」を0にリセットします。", "リセット確認", "YesNo Icon?")
        if result != "Yes"
            return
        try {
            this.Service.Reset(id)
            this.RefreshSelected()
            this.RefreshListValue(id)
        } catch as err {
            this.ShowError(err)
        }
    }

    OnCounterSelected(ctrl, row, selected) {
        if this.RefreshingList || this.App.MaintenanceMode || !selected
            return
        this.SelectCounter(this.CounterIdFromListRow(row))
    }

    CounterIdFromListRow(row) {
        if row < ListViewCustomDraw.AutoHotkeyRowBase || row > this.CounterList.GetCount()
            return ""
        idText := this.CounterList.GetText(row, MainWindow.CounterListIdColumn)
        if !RegExMatch(idText, "^\d+$")
            return ""
        counterId := Integer(idText)
        if !this.State.Counters.Has(counterId)
            return ""
        return counterId
    }

    FindCounterListRow(counterId) {
        idText := counterId ""
        Loop this.CounterList.GetCount() {
            if this.CounterList.GetText(A_Index, MainWindow.CounterListIdColumn) = idText
                return A_Index
        }
        return 0
    }

    OnCounterListCustomDraw(ctrl, lParam) {
        drawStage := ListViewCustomDraw.Stage(lParam)
        if drawStage = ListViewCustomDraw.DrawStagePrePaint
            return ListViewCustomDraw.ResultNotifyItemDraw | ListViewCustomDraw.ResultNotifyPostPaint
        if drawStage = ListViewCustomDraw.DrawStagePostPaint {
            ListViewGroupDraw.DrawHeaders(ctrl, this.CounterGroups, ListViewCustomDraw.DeviceContext(lParam))
            return ListViewCustomDraw.ResultDefault
        }
        if ListViewGroups.DrawType(lParam) != ListViewGroups.DrawItem
            return ListViewCustomDraw.ResultDefault
        if drawStage = ListViewCustomDraw.DrawStageItemPrePaint
            return ListViewCustomDraw.ResultNotifySubItemDraw
        if drawStage != ListViewCustomDraw.DrawStageSubItemPrePaint
            return ListViewCustomDraw.ResultDefault
        subItem := ListViewCustomDraw.SubItem(lParam)
        if subItem = MainWindow.CounterListValueSubItem || subItem = MainWindow.CounterListTargetSubItem {
            ListViewCustomDraw.SetTextColor(lParam, AppColors.Black)
            return ListViewCustomDraw.ResultNewFont
        }
        if subItem != MainWindow.CounterListNameSubItem
            return ListViewCustomDraw.ResultDefault
        counterId := this.CounterIdFromListRow(ListViewCustomDraw.Row(lParam))
        if counterId = ""
            return ListViewCustomDraw.ResultDefault
        ListViewCustomDraw.SetTextColor(lParam, this.State.Counters[counterId].Color)
        return ListViewCustomDraw.ResultNewFont
    }

    RefreshList() {
        this.RefreshingList := true
        this.CounterList.Opt("-Redraw")
        try {
            ListViewGroups.Clear(this.CounterList)
            this.CounterGroups := Map()
            this.CounterDrop.Delete()
            this.DropIds := []
            labels := []
            groupIds := Map()
            for counter in this.State.ActiveCounters() {
                categoryId := counter.CategoryId
                category := this.State.CategoryName(categoryId)
                row := this.CounterList.Add("", counter.Name, counter.Value, CounterDisplay.TargetValue(counter), counter.Id)
                if !groupIds.Has(categoryId) {
                    groupId := groupIds.Count + 1
                    color := this.State.CategoryColor(categoryId)
                    this.CounterGroups[groupId] := {Name: category, Color: color}
                    ListViewGroups.Insert(this.CounterList, groupId, category)
                    groupIds[categoryId] := groupId
                }
                ListViewGroups.Assign(this.CounterList, row, groupIds[categoryId])
                this.DropIds.Push(counter.Id)
                labels.Push(category " / " counter.Name)
            }
            if labels.Length > 0 {
                ListViewGroups.SetEnabled(this.CounterList, true)
                this.CounterDrop.Add(labels)
            }
            this.CounterDrop.Enabled := labels.Length > 0
            UiLayout.FitColumns(this.CounterList, MainWindow.CounterListIdColumn - 1)
            this.SyncSelection()
        } finally {
            this.CounterList.Opt("+Redraw")
            this.RefreshingList := false
        }
        this.RefreshSelected(true)
    }

    RefreshListValue(counterId) {
        row := this.FindCounterListRow(counterId)
        if row = 0 || !this.State.Counters.Has(counterId)
            return
        counter := this.State.Counters[counterId]
        column := MainWindow.CounterListValueSubItem + 1
        this.CounterList.Modify(row, "Col" column, counter.Value)
        requiredWidth := UiLayout.ListTextWidthPixels(this.CounterList, counter.Value)
        if requiredWidth > UiLayout.ListColumnWidthPixels(this.CounterList, column)
            UiLayout.SetListColumnWidthPixels(this.CounterList, column, requiredWidth)
    }

    CalculateTargetProgress(value, target) {
        if target <= 0
            return value >= target ? 100 : 0
        if value <= 0
            return 0
        if value >= target
            return 100
        quotient := target // 100
        remainder := Mod(target, 100)
        low := 0
        high := 99
        while low < high {
            middle := (low + high + 1) // 2
            threshold := quotient * middle
            remainderProduct := remainder * middle
            threshold := Validators.SafeAdd(threshold, remainderProduct // 100)
            if Mod(remainderProduct, 100) != 0
                threshold := Validators.SafeAdd(threshold, 1)
            if value >= threshold
                low := middle
            else
                high := middle - 1
        }
        return low
    }

    RefreshTargetDisplay(counter := "") {
        this.HasTarget := IsObject(counter) && counter.Target != ""
        if !this.HasTarget {
            UiLayout.SetText(this.TargetText, "目標: なし")
            this.TargetProgress.Value := 0
            this.TargetProgress.Visible := false
            return
        }
        progress := this.CalculateTargetProgress(counter.Value, counter.Target)
        this.TargetProgress.Value := progress
        if counter.Target <= 0 {
            if counter.Value >= counter.Target
                UiLayout.SetText(this.TargetText, "目標: " counter.Target "　状態: 到達")
            else
                UiLayout.SetText(this.TargetText, "目標: " counter.Target "　状態: 未到達")
            return
        }
        if counter.Value >= counter.Target {
            UiLayout.SetText(this.TargetText, "目標: " counter.Target "　進捗: 100%　状態: 到達")
            return
        }
        remaining := Validators.DifferenceOrBlank(counter.Target, counter.Value)
        if remaining = ""
            UiLayout.SetText(this.TargetText, "目標: " counter.Target "　進捗: " progress "%　状態: 未到達")
        else
            UiLayout.SetText(this.TargetText, "目標: " counter.Target "　進捗: " progress "%　残り: " remaining)
    }

    RefreshSelected(forceLayout := false) {
        hadTarget := this.HasTarget
        id := this.State.SelectedCounterId
        selected := id != "" && this.State.Counters.Has(id) && !this.State.Counters[id].Archived
        this.IncrementButton.Enabled := selected
        this.MinusButton.Enabled := selected
        this.ActionsButton.Enabled := selected
        if !selected {
            UiLayout.SetText(this.SelectedCategory, "")
            UiLayout.SetText(this.SelectedName, "カウンターを選択してください")
            this.SetDisplayColors(AppColors.InactiveText, AppColors.InactiveText)
            UiLayout.SetText(this.CountText, "—")
            UiLayout.SetText(this.IncrementButton, "加算")
            UiLayout.SetText(this.MinusButton, "減算")
            this.RefreshTargetDisplay()
        } else {
            counter := this.State.Counters[id]
            UiLayout.SetText(this.SelectedCategory, this.State.CategoryName(counter.CategoryId))
            categoryColor := this.State.CategoryColor(counter.CategoryId)
            UiLayout.SetText(this.SelectedName, counter.Name)
            this.SetDisplayColors(categoryColor, counter.Color)
            UiLayout.SetText(this.CountText, counter.Value)
            UiLayout.SetText(this.IncrementButton, "加算`n+" counter.IncrementStep)
            UiLayout.SetText(this.MinusButton, "減算`n−" counter.DecrementStep)
            this.RefreshTargetDisplay(counter)
        }
        signature := this.LayoutSignature()
        previousLayout := this.LastLayoutSignature
        this.LastLayoutSignature := signature
        if this.Shown {
            if this.CompactMode && hadTarget != this.HasTarget
                this.ShowPreferred()
            else if forceLayout || previousLayout != signature
                this.Relayout()
            else {
                this.UpdateCountFont()
                UiLayout.Redraw(this.CountText.Hwnd)
            }
        }
    }

    SetDisplayColors(categoryColor, nameColor) {
        if this.CategoryTextColor != categoryColor {
            this.SelectedCategory.SetFont("c" categoryColor)
            this.CategoryTextColor := categoryColor
        }
        if this.NameTextColor != nameColor {
            this.SelectedName.SetFont("c" nameColor)
            this.NameTextColor := nameColor
        }
    }

    LayoutSignature() {
        count := UiLayout.TextSize(this.CountText, this.CountText.Text, UiLayout.WindowFontSize)
        target := UiLayout.TextSize(this.TargetText, this.TargetText.Text)
        return this.SelectedCategory.Text "`t" this.SelectedName.Text "`t" this.IncrementButton.Text "`t" this.MinusButton.Text "`t" count[1] "`t" target[1] "`t" target[2] "`t" this.HasTarget
    }

    SetPersistenceStatus(status, message) {
        previousText := this.StatusText.Text
        wasVisible := this.StatusText.Visible
        UiLayout.SetText(this.StatusText, status = "error" ? message : "")
        this.StatusText.Visible := status = "error"
        if this.Shown && (wasVisible != this.StatusText.Visible || previousText != this.StatusText.Text) {
            if this.CompactMode && wasVisible != this.StatusText.Visible
                this.ShowPreferred()
            else
                this.Relayout()
        }
    }

    ShowError(err) {
        this.App.ShowMessage(this.Gui, err.Message, "エラー", "Iconx")
    }
}

class CounterEditor {
    __New(app, counterId := "", ownerGui := "") {
        this.App := app
        this.CounterId := counterId
        this.CategoryIds := []
        title := counterId = "" ? "カウンター追加" : "カウンター編集"
        this.Gui := this.App.CreateGui(title, ownerGui)
        UiLayout.Configure(this.Gui)
        nameLabel := this.Gui.AddText(, "名称")
        this.NameEdit := this.Gui.AddEdit("r1")
        categoryLabel := this.Gui.AddText(, "カテゴリ")
        this.CategoryDrop := this.Gui.AddDropDownList()
        this.CategoryDrop.Add(["未分類"])
        this.CategoryIds.Push("")
        for category in this.App.State.ActiveCategories() {
            this.CategoryDrop.Add([category.Name])
            this.CategoryIds.Push(category.Id)
        }
        if counterId != "" {
            current := this.App.State.Counters[counterId]
            if current.CategoryId != "" && this.App.State.Categories.Has(current.CategoryId) {
                currentCategory := this.App.State.Categories[current.CategoryId]
                if currentCategory.Archived {
                    this.CategoryDrop.Add(["（アーカイブ済み）" currentCategory.Name])
                    this.CategoryIds.Push(currentCategory.Id)
                }
            }
        }
        incrementLabel := this.Gui.AddText(, "加算幅")
        this.IncrementEdit := this.Gui.AddEdit("r1", "1")
        decrementLabel := this.Gui.AddText(, "減算幅")
        this.DecrementEdit := this.Gui.AddEdit("r1", "1")
        targetLabel := this.Gui.AddText(, "目標値")
        this.TargetEdit := this.Gui.AddEdit("r1")
        colorLabel := this.Gui.AddText(, "色")
        initialColor := counterId = "" ? AppColors.Black : this.App.State.Counters[counterId].Color
        this.ColorPicker := ColorPalettePicker(this.Gui, initialColor)
        this.SaveButton := this.Gui.AddButton("Default", "保存")
        this.CancelButton := this.Gui.AddButton(, "キャンセル")
        this.Layout := EditorLayout(this.Gui, [[nameLabel, this.NameEdit], [categoryLabel, this.CategoryDrop], [incrementLabel, this.IncrementEdit], [decrementLabel, this.DecrementEdit], [targetLabel, this.TargetEdit]], [this.SaveButton, this.CancelButton], this.ColorPicker, colorLabel)
        this.CategoryDrop.Choose(1)
        this.SaveButton.OnEvent("Click", ObjBindMethod(this, "Save"))
        this.CancelButton.OnEvent("Click", (*) => this.Close())
        this.Gui.OnEvent("Close", (*) => this.Close())
        if counterId != ""
            this.LoadCounter()
    }

    Show() {
        this.Layout.Show()
    }

    LoadCounter() {
        counter := this.App.State.Counters[this.CounterId]
        this.NameEdit.Value := counter.Name
        this.IncrementEdit.Value := counter.IncrementStep
        this.DecrementEdit.Value := counter.DecrementStep
        this.TargetEdit.Value := counter.Target
        selected := 1
        for index, categoryId in this.CategoryIds {
            if categoryId = counter.CategoryId {
                selected := index
                break
            }
        }
        this.CategoryDrop.Choose(selected)
    }

    Save(*) {
        try {
            name := Validators.RequireName(this.NameEdit.Value)
            incrementStep := Validators.ParsePositiveInteger(this.IncrementEdit.Value, "加算幅")
            decrementStep := Validators.ParsePositiveInteger(this.DecrementEdit.Value, "減算幅")
            target := Validators.ParseNullableInteger(this.TargetEdit.Value, "目標値")
            color := Validators.RequireColor(this.ColorPicker.GetColor())
            selectedIndex := this.CategoryDrop.Value
            if selectedIndex < 1
                selectedIndex := 1
            categoryId := this.CategoryIds[selectedIndex]
            if this.CounterId = ""
                this.App.Service.CreateCounter(name, categoryId, incrementStep, decrementStep, target, color)
            else
                this.App.Service.UpdateCounter(this.CounterId, name, categoryId, incrementStep, decrementStep, target, color)
            this.App.RefreshAllWindows()
            this.Close()
        } catch as err {
            this.App.ShowMessage(this.Gui, err.Message, "入力エラー", "Iconx")
        }
    }

    Close() {
        this.Layout.Viewport.Close()
        try this.Gui.Destroy()
        this.App.Editor := ""
    }
}

class CategoryEditor {
    __New(app, categoryId := "", ownerGui := "") {
        this.App := app
        this.CategoryId := categoryId
        title := categoryId = "" ? "カテゴリ追加" : "カテゴリ編集"
        this.Gui := this.App.CreateGui(title, ownerGui)
        UiLayout.Configure(this.Gui)
        nameLabel := this.Gui.AddText(, "名称")
        this.NameEdit := this.Gui.AddEdit("r1")
        colorLabel := this.Gui.AddText(, "色")
        initialColor := categoryId = "" ? AppColors.Black : this.App.State.Categories[categoryId].Color
        this.ColorPicker := ColorPalettePicker(this.Gui, initialColor)
        save := this.Gui.AddButton("Default", "保存")
        cancel := this.Gui.AddButton(, "キャンセル")
        this.Layout := EditorLayout(this.Gui, [[nameLabel, this.NameEdit]], [save, cancel], this.ColorPicker, colorLabel)
        save.OnEvent("Click", ObjBindMethod(this, "Save"))
        cancel.OnEvent("Click", (*) => this.Close())
        this.Gui.OnEvent("Close", (*) => this.Close())
        if categoryId != "" {
            category := this.App.State.Categories[categoryId]
            this.NameEdit.Value := category.Name
        }
    }

    Show() {
        this.Layout.Show()
    }

    Save(*) {
        try {
            name := Validators.RequireName(this.NameEdit.Value)
            color := Validators.RequireColor(this.ColorPicker.GetColor())
            if this.CategoryId = ""
                this.App.Service.CreateCategory(name, color)
            else
                this.App.Service.UpdateCategory(this.CategoryId, name, color)
            this.App.RefreshAllWindows()
            this.Close()
        } catch as err {
            this.App.ShowMessage(this.Gui, err.Message, "入力エラー", "Iconx")
        }
    }

    Close() {
        this.Layout.Viewport.Close()
        try this.Gui.Destroy()
        this.App.CategoryEditorWindow := ""
    }
}

class ManagerWindow {
    static CounterListCategorySubItem := 1
    static CounterListNameSubItem := 2
    static CounterListIdColumn := 8
    static CategoryListNameSubItem := 1
    static CategoryListIdColumn := 3
    static CounterTab := 1
    static CategoryTab := 2
    static ActiveFilter := 1
    static ArchivedFilter := 2
    static AllFilter := 3
    static TabAdjustRectMessage := 0x1328

    __New(app, ownerGui := "") {
        this.App := app
        this.Gui := this.App.CreateGui("管理", ownerGui)
        UiLayout.Configure(this.Gui)
        this.Refreshing := false
        this.AddButton := this.Gui.AddButton(, "＋ カウンターを追加")
        this.Filter := this.Gui.AddDropDownList("Choose" ManagerWindow.ActiveFilter, ["有効", "アーカイブ済み", "すべて"])
        this.FilterLabel := this.Gui.AddText(, "状態")
        this.Tabs := this.Gui.AddTab3(, ["カウンター", "カテゴリ"])
        this.Tabs.UseTab(ManagerWindow.CounterTab)
        this.CounterList := this.Gui.AddListView("-Multi", ["状態", "カテゴリ", "名称", "値", "+幅", "-幅", "目標", ""])
        this.CounterList.OnNotify(ListViewCustomDraw.NotificationCode, ObjBindMethod(this, "OnCounterListCustomDraw"))
        this.CounterList.ModifyCol(ManagerWindow.CounterListIdColumn, 0)
        this.Tabs.UseTab(ManagerWindow.CategoryTab)
        this.CategoryList := this.Gui.AddListView("-Multi", ["状態", "名称", ""])
        this.CategoryList.OnNotify(ListViewCustomDraw.NotificationCode, ObjBindMethod(this, "OnCategoryListCustomDraw"))
        this.CategoryList.ModifyCol(ManagerWindow.CategoryListIdColumn, 0)
        this.Tabs.UseTab()
        this.EditButton := this.Gui.AddButton(, "編集")
        this.SetValueButton := this.Gui.AddButton(, "値を設定")
        this.MoreButton := this.Gui.AddButton(, "…")
        this.CloseButton := this.Gui.AddButton(, "閉じる")
        this.AddButton.OnEvent("Click", ObjBindMethod(this, "AddItem"))
        this.EditButton.OnEvent("Click", ObjBindMethod(this, "EditItem"))
        this.SetValueButton.OnEvent("Click", ObjBindMethod(this, "SetCounterValue"))
        this.MoreButton.OnEvent("Click", ObjBindMethod(this, "ShowActions"))
        this.CloseButton.OnEvent("Click", (*) => this.Close())
        this.Tabs.OnEvent("Change", ObjBindMethod(this, "OnTabChanged"))
        this.Filter.OnEvent("Change", ObjBindMethod(this, "Refresh"))
        this.CounterList.OnEvent("ItemSelect", ObjBindMethod(this, "OnSelectionChanged"))
        this.CategoryList.OnEvent("ItemSelect", ObjBindMethod(this, "OnSelectionChanged"))
        this.Gui.OnEvent("Close", (*) => this.Close())
        this.Viewport := UiViewport(this.Gui, ObjBindMethod(this, "Layout"))
        this.Refresh()
    }

    Show() {
        contentWidth := Max(UiLayout.ListContentWidth(this.CounterList, ManagerWindow.CounterListIdColumn - 1), UiLayout.ListContentWidth(this.CategoryList, ManagerWindow.CategoryListIdColumn - 1))
        topWidth := UiLayout.ButtonSize(this.AddButton)[1] + UiLayout.Gap + this.FilterWidth() + UiLayout.TextSize(this.FilterLabel, this.FilterLabel.Text)[1] + UiLayout.Gap
        width := 2 * UiLayout.Inset + Max(topWidth, contentWidth)
        available := UiLayout.WorkArea(this.Gui)
        width := Min(width, available[1])
        extent := this.Layout(width, 0, false)
        list := this.IsCounterTab() ? this.CounterList : this.CategoryList
        additionalRows := UiLayout.ListMinimumHeight(list, Max(1, list.GetCount())) - UiLayout.ListMinimumHeight(list)
        this.Viewport.Show(width, Min(available[2], extent[2] + additionalRows))
    }

    FilterWidth() {
        return UiLayout.TextSize(this.Filter, "アーカイブ済み")[1] + 2 * UiLayout.Gap + UiLayout.ToLogical(SysGet(UiLayout.VerticalScrollWidthMetric))
    }

    TabInsets(width, height) {
        rect := Buffer(UiLayout.RectSize, 0)
        NumPut("Int", UiLayout.ToPixels(width), "Int", UiLayout.ToPixels(height), rect, UiLayout.RectRightOffset)
        SendMessage(ManagerWindow.TabAdjustRectMessage, 0, rect.Ptr, this.Tabs.Hwnd)
        return [UiLayout.ToLogical(NumGet(rect, 0, "Int")), UiLayout.ToLogical(NumGet(rect, UiLayout.RectTopOffset, "Int")), width - Floor(NumGet(rect, UiLayout.RectRightOffset, "Int") * UiLayout.StandardDpi / A_ScreenDPI), height - Floor(NumGet(rect, UiLayout.RectBottomOffset, "Int") * UiLayout.StandardDpi / A_ScreenDPI)]
    }

    Layout(width, height, place := true) {
        x := UiLayout.Inset
        y := x
        add := UiLayout.ButtonSize(this.AddButton)
        filterWidth := this.FilterWidth()
        filterHeight := UiLayout.Height(this.Filter)
        label := UiLayout.TextSize(this.FilterLabel, this.FilterLabel.Text)
        controls := []
        for control in [this.EditButton, this.SetValueButton, this.MoreButton] {
            if control.Visible
                controls.Push(control)
        }
        controls.Push(this.CloseButton)
        actionHeight := UiLayout.RowHeight(controls)
        actionWidth := UiLayout.RowWidth(controls)
        filterRowWidth := label[1] + UiLayout.Gap + filterWidth
        tabsWidth := UiLayout.TextSize(this.Tabs, "カウンター　カテゴリ")[1] + 4 * UiLayout.Gap
        width := Max(width, 2 * x + Max(add[1], filterRowWidth, actionWidth, tabsWidth))
        right := width - x
        innerWidth := width - 2 * x
        topHeight := Max(add[2], filterHeight, label[2])
        if place
            UiLayout.Place(this.AddButton, x, y, add[1], add[2])
        if innerWidth < add[1] + UiLayout.Gap + filterRowWidth
            y += add[2] + UiLayout.Gap
        if place {
            UiLayout.Place(this.Filter, right - filterWidth, y, filterWidth)
            UiLayout.Place(this.FilterLabel, right - filterRowWidth, y, label[1], label[2])
        }
        y += topHeight + UiLayout.Gap
        list := this.IsCounterTab() ? this.CounterList : this.CategoryList
        minimumListHeight := UiLayout.ListMinimumHeight(list)
        insets := this.TabInsets(innerWidth, Max(minimumListHeight, height - y))
        tabMinimum := insets[2] + insets[4] + minimumListHeight
        height := Max(height, y + tabMinimum + UiLayout.Gap + actionHeight + x)
        actionY := height - x - actionHeight
        tabHeight := actionY - UiLayout.Gap - y
        if place {
            UiLayout.Place(this.Tabs, x, y, innerWidth, tabHeight)
            insets := this.TabInsets(innerWidth, tabHeight)
            listX := x + insets[1]
            listY := y + insets[2]
            listWidth := Max(1, innerWidth - insets[1] - insets[3])
            listHeight := Max(1, tabHeight - insets[2] - insets[4])
            UiLayout.Place(this.CounterList, listX, listY, listWidth, listHeight)
            UiLayout.Place(this.CategoryList, listX, listY, listWidth, listHeight)
            for control in controls {
                if control = this.CloseButton
                    break
                buttonWidth := UiLayout.ButtonSize(control)[1]
                UiLayout.Place(control, x, actionY, buttonWidth, actionHeight)
                x += buttonWidth + UiLayout.Gap
            }
            UiLayout.PlaceButtons([this.CloseButton], right, actionY, actionHeight)
        }
        return [width, height]
    }

    IsCounterTab() {
        return this.Tabs.Value = ManagerWindow.CounterTab
    }

    MatchesFilter(archived) {
        return this.Filter.Value = ManagerWindow.AllFilter || (archived ? this.Filter.Value = ManagerWindow.ArchivedFilter : this.Filter.Value = ManagerWindow.ActiveFilter)
    }

    SelectedItem() {
        if this.IsCounterTab() {
            id := this.SelectedCounterId()
            return id = "" ? "" : this.App.State.Counters[id]
        }
        id := this.SelectedCategoryId()
        return id = "" ? "" : this.App.State.Categories[id]
    }

    OnTabChanged(*) {
        this.AddButton.Text := this.IsCounterTab() ? "＋ カウンターを追加" : "＋ カテゴリを追加"
        this.RefreshActions()
    }

    OnSelectionChanged(*) {
        if !this.Refreshing
            this.RefreshActions()
    }

    RefreshActions() {
        item := this.SelectedItem()
        selected := IsObject(item)
        this.EditButton.Visible := selected
        this.SetValueButton.Visible := selected && this.IsCounterTab() && !item.Archived
        this.MoreButton.Visible := selected
        this.Viewport.Refresh()
    }

    AddItem(*) {
        if this.IsCounterTab()
            this.App.OpenCounterEditor("", this.Gui)
        else
            this.App.OpenCategoryEditor("", this.Gui)
    }

    EditItem(*) {
        if this.IsCounterTab()
            this.EditCounter()
        else
            this.EditCategory()
    }

    ShowActions(*) {
        item := this.SelectedItem()
        if !IsObject(item)
            return
        actions := Menu()
        if this.IsCounterTab() {
            if item.Archived {
                actions.Add("復元", ObjBindMethod(this, "RestoreCounter"))
                actions.Add("完全削除", ObjBindMethod(this, "PurgeCounter"))
            } else
                actions.Add("アーカイブ", ObjBindMethod(this, "ArchiveCounter"))
        } else {
            if item.Archived {
                actions.Add("復元", ObjBindMethod(this, "RestoreCategory"))
                actions.Add("完全削除", ObjBindMethod(this, "PurgeCategory"))
            } else
                actions.Add("アーカイブ", ObjBindMethod(this, "ArchiveCategory"))
        }
        actions.Show()
    }

    CounterIdFromListRow(row) {
        if row < ListViewCustomDraw.AutoHotkeyRowBase || row > this.CounterList.GetCount()
            return ""
        idText := this.CounterList.GetText(row, ManagerWindow.CounterListIdColumn)
        if !RegExMatch(idText, "^\d+$")
            return ""
        counterId := Integer(idText)
        if !this.App.State.Counters.Has(counterId)
            return ""
        return counterId
    }

    CategoryIdFromListRow(row) {
        if row < ListViewCustomDraw.AutoHotkeyRowBase || row > this.CategoryList.GetCount()
            return ""
        idText := this.CategoryList.GetText(row, ManagerWindow.CategoryListIdColumn)
        if !RegExMatch(idText, "^\d+$")
            return ""
        categoryId := Integer(idText)
        if !this.App.State.Categories.Has(categoryId)
            return ""
        return categoryId
    }

    SelectedCounterId() {
        row := this.CounterList.GetNext()
        return this.CounterIdFromListRow(row)
    }

    SelectedCategoryId() {
        row := this.CategoryList.GetNext()
        return this.CategoryIdFromListRow(row)
    }

    OnCounterListCustomDraw(ctrl, lParam) {
        drawStage := ListViewCustomDraw.Stage(lParam)
        if drawStage = ListViewCustomDraw.DrawStagePrePaint
            return ListViewCustomDraw.ResultNotifyItemDraw
        if drawStage = ListViewCustomDraw.DrawStageItemPrePaint
            return ListViewCustomDraw.ResultNotifySubItemDraw
        if drawStage != ListViewCustomDraw.DrawStageSubItemPrePaint
            return ListViewCustomDraw.ResultDefault
        row := ListViewCustomDraw.Row(lParam)
        counterId := this.CounterIdFromListRow(row)
        if counterId = ""
            return ListViewCustomDraw.ResultDefault
        counter := this.App.State.Counters[counterId]
        subItem := ListViewCustomDraw.SubItem(lParam)
        if subItem = ManagerWindow.CounterListCategorySubItem {
            color := this.App.State.CategoryColor(counter.CategoryId)
        } else if subItem = ManagerWindow.CounterListNameSubItem {
            color := counter.Color
        } else {
            color := AppColors.Black
        }
        ListViewCustomDraw.SetTextColor(lParam, color)
        return ListViewCustomDraw.ResultNewFont
    }

    OnCategoryListCustomDraw(ctrl, lParam) {
        drawStage := ListViewCustomDraw.Stage(lParam)
        if drawStage = ListViewCustomDraw.DrawStagePrePaint
            return ListViewCustomDraw.ResultNotifyItemDraw
        if drawStage = ListViewCustomDraw.DrawStageItemPrePaint
            return ListViewCustomDraw.ResultNotifySubItemDraw
        if drawStage != ListViewCustomDraw.DrawStageSubItemPrePaint
            return ListViewCustomDraw.ResultDefault
        row := ListViewCustomDraw.Row(lParam)
        categoryId := this.CategoryIdFromListRow(row)
        if categoryId = ""
            return ListViewCustomDraw.ResultDefault
        category := this.App.State.Categories[categoryId]
        subItem := ListViewCustomDraw.SubItem(lParam)
        color := subItem = ManagerWindow.CategoryListNameSubItem ? category.Color : AppColors.Black
        ListViewCustomDraw.SetTextColor(lParam, color)
        return ListViewCustomDraw.ResultNewFont
    }

    Refresh(*) {
        counterId := this.SelectedCounterId()
        categoryId := this.SelectedCategoryId()
        this.Refreshing := true
        try {
            this.CounterList.Delete()
            counters := []
            for id, counter in this.App.State.Counters
                counters.Push(counter)
            CollectionUtil.Sort(counters, (a, b) => a.SortOrder = b.SortOrder ? CollectionUtil.CompareNumber(a.Id, b.Id) : CollectionUtil.CompareNumber(a.SortOrder, b.SortOrder))
            for counter in counters {
                if !this.MatchesFilter(counter.Archived)
                    continue
                status := counter.Archived ? "アーカイブ済み" : "有効"
                this.CounterList.Add("", status, this.App.State.CategoryName(counter.CategoryId), counter.Name, counter.Value, counter.IncrementStep, counter.DecrementStep, CounterDisplay.TargetValue(counter), counter.Id)
            }
            this.CategoryList.Delete()
            categories := []
            for id, category in this.App.State.Categories
                categories.Push(category)
            CollectionUtil.Sort(categories, (a, b) => a.SortOrder = b.SortOrder ? CollectionUtil.CompareNumber(a.Id, b.Id) : CollectionUtil.CompareNumber(a.SortOrder, b.SortOrder))
            for category in categories {
                if !this.MatchesFilter(category.Archived)
                    continue
                status := category.Archived ? "アーカイブ済み" : "有効"
                this.CategoryList.Add("", status, category.Name, category.Id)
            }
            UiLayout.FitColumns(this.CounterList, ManagerWindow.CounterListIdColumn - 1)
            UiLayout.FitColumns(this.CategoryList, ManagerWindow.CategoryListIdColumn - 1)
            this.RestoreSelection(this.CounterList, ManagerWindow.CounterListIdColumn, counterId)
            this.RestoreSelection(this.CategoryList, ManagerWindow.CategoryListIdColumn, categoryId)
        } finally {
            this.Refreshing := false
        }
        this.RefreshActions()
    }

    RestoreSelection(list, idColumn, id) {
        if id = ""
            return
        Loop list.GetCount() {
            if list.GetText(A_Index, idColumn) = id {
                list.Modify(A_Index, "Select Focus Vis")
                return
            }
        }
    }

    EditCounter(*) {
        id := this.SelectedCounterId()
        if id = ""
            return
        this.App.OpenCounterEditor(id, this.Gui)
    }

    ArchiveCounter(*) {
        id := this.SelectedCounterId()
        if id = ""
            return
        counter := this.App.State.Counters[id]
        if counter.Archived
            return
        try {
            this.App.Service.ArchiveCounter(id)
            this.App.SelectFallbackCounter()
            this.App.RefreshAllWindows()
        } catch as err {
            this.App.ShowMessage(this.Gui, err.Message, "エラー", "Iconx")
        }
    }

    RestoreCounter(*) {
        id := this.SelectedCounterId()
        if id = ""
            return
        try {
            this.App.Service.RestoreCounter(id)
            this.App.RefreshAllWindows()
        } catch as err {
            this.App.ShowMessage(this.Gui, err.Message, "エラー", "Iconx")
        }
    }

    PurgeCounter(*) {
        id := this.SelectedCounterId()
        if id = ""
            return
        counter := this.App.State.Counters[id]
        if !counter.Archived {
            this.App.ShowMessage(this.Gui, "完全削除はアーカイブ済みカウンターだけが対象です。", "完全削除", "Icon!")
            return
        }
        if this.App.ShowMessage(this.Gui, "「" counter.Name "」を現在データから完全削除します。", "完全削除確認", "YesNo Icon!") != "Yes"
            return
        try {
            this.App.PurgeCounterAndReload(id)
        } catch as err {
            this.App.ShowMessage(this.Gui, err.Message, "エラー", "Iconx")
        }
    }

    SetCounterValue(*) {
        id := this.SelectedCounterId()
        if id = ""
            return
        this.App.SetCounterValue(id, this.Gui)
    }

    EditCategory(*) {
        id := this.SelectedCategoryId()
        if id = ""
            return
        this.App.OpenCategoryEditor(id, this.Gui)
    }

    ArchiveCategory(*) {
        id := this.SelectedCategoryId()
        if id = ""
            return
        try {
            this.App.Service.ArchiveCategory(id)
            this.App.RefreshAllWindows()
        } catch as err {
            this.App.ShowMessage(this.Gui, err.Message, "エラー", "Iconx")
        }
    }

    RestoreCategory(*) {
        id := this.SelectedCategoryId()
        if id = ""
            return
        try {
            this.App.Service.RestoreCategory(id)
            this.App.RefreshAllWindows()
        } catch as err {
            this.App.ShowMessage(this.Gui, err.Message, "エラー", "Iconx")
        }
    }

    PurgeCategory(*) {
        id := this.SelectedCategoryId()
        if id = ""
            return
        category := this.App.State.Categories[id]
        if !category.Archived {
            this.App.ShowMessage(this.Gui, "完全削除はアーカイブ済みカテゴリだけが対象です。", "完全削除", "Icon!")
            return
        }
        message := "「" category.Name "」を現在データから完全削除します。`n`n現在このカテゴリを参照しているカウンターは未分類になります。"
        if this.App.ShowMessage(this.Gui, message, "完全削除確認", "YesNo Icon!") != "Yes"
            return
        try {
            this.App.PurgeCategoryAndReload(id)
        } catch as err {
            this.App.ShowMessage(this.Gui, err.Message, "エラー", "Iconx")
        }
    }

    Close() {
        if IsObject(this.App.Editor)
            this.App.Editor.Close()
        if IsObject(this.App.CategoryEditorWindow)
            this.App.CategoryEditorWindow.Close()
        this.Viewport.Close()
        try this.Gui.Destroy()
        this.App.Manager := ""
    }
}

class SettingsWindow {
    __New(app, ownerGui := "") {
        this.App := app
        this.Gui := this.App.CreateGui("設定", ownerGui)
        UiLayout.Configure(this.Gui)
        this.GlobalCheck := this.Gui.AddCheckBox(UiLayout.ButtonMultilineStyle, "グローバルホットキー Ctrl+Alt+↑ / Ctrl+Alt+↓ を有効化")
        this.GlobalCheck.Value := this.App.State.GlobalHotkeysEnabled
        this.AlwaysOnTopCheck := this.Gui.AddCheckBox(UiLayout.ButtonMultilineStyle, "Tally Counter のウィンドウを常に最前面に表示")
        this.AlwaysOnTopCheck.Value := this.App.State.AlwaysOnTopEnabled
        this.SaveButton := this.Gui.AddButton("Default", "保存")
        this.CancelButton := this.Gui.AddButton(, "キャンセル")
        this.SaveButton.OnEvent("Click", ObjBindMethod(this, "Save"))
        this.CancelButton.OnEvent("Click", (*) => this.Close())
        this.Gui.OnEvent("Close", (*) => this.Close())
        this.Viewport := UiViewport(this.Gui, ObjBindMethod(this, "Layout"))
    }

    Show() {
        width := 2 * UiLayout.Inset + Max(UiLayout.TextSize(this.GlobalCheck, this.GlobalCheck.Text)[1], UiLayout.TextSize(this.AlwaysOnTopCheck, this.AlwaysOnTopCheck.Text)[1]) + 2 * UiLayout.Gap
        available := UiLayout.WorkArea(this.Gui)
        width := Min(width, available[1])
        extent := this.Layout(width, 0, false)
        this.Viewport.Show(width, extent[2])
    }

    Layout(width, height, place := true) {
        x := UiLayout.Inset
        buttons := [this.SaveButton, this.CancelButton]
        width := Max(width, 2 * x + UiLayout.RowWidth(buttons))
        globalHeight := UiLayout.CheckBoxHeight(this.GlobalCheck, width - 2 * x)
        topHeight := UiLayout.CheckBoxHeight(this.AlwaysOnTopCheck, width - 2 * x)
        buttonHeight := UiLayout.RowHeight(buttons)
        y := x + globalHeight + UiLayout.Gap
        height := Max(height, y + topHeight + UiLayout.SectionGap + buttonHeight + x)
        if place {
            UiLayout.Place(this.GlobalCheck, x, x, width - 2 * x, globalHeight)
            UiLayout.Place(this.AlwaysOnTopCheck, x, y, width - 2 * x, topHeight)
            UiLayout.PlaceButtons(buttons, width - x, height - x - buttonHeight, buttonHeight)
        }
        return [width, height]
    }

    Save(*) {
        if this.App.MaintenanceMode
            return
        this.App.State.GlobalHotkeysEnabled := this.GlobalCheck.Value ? 1 : 0
        this.App.State.AlwaysOnTopEnabled := this.AlwaysOnTopCheck.Value ? 1 : 0
        this.App.ConfigureGlobalHotkeys()
        this.App.ApplyAlwaysOnTopToOpenWindows()
        this.App.SaveSettingsSafely()
        this.Close()
    }

    Close() {
        this.Viewport.Close()
        try this.Gui.Destroy()
        this.App.SettingsWindowObject := ""
    }
}

class TallyApp {
    __New() {
        this.Main := ""
        this.MaintenanceMode := false
        try {
            this.Persistence := PersistenceManager(A_ScriptDir "\data")
            this.State := this.Persistence.LoadState()
        } catch as err {
            MsgBox("データを安全に読み込めないため起動を停止します。既存データは初期化していません。`n`n" err.Message, "復元エラー", "Iconx")
            ExitApp(2)
        }
        this.Service := CounterService(this.State, this.Persistence)
        this.Manager := ""
        this.Editor := ""
        this.CategoryEditorWindow := ""
        this.SettingsWindowObject := ""
        this.Main := MainWindow(this)
        this.Persistence.SetStatusCallback(ObjBindMethod(this, "OnPersistenceStatus"))
        this.ConfigureGlobalHotkeys()
        OnExit(ObjBindMethod(this, "OnExit"))
    }

    Run() {
        this.Main.Show()
    }

    CreateGui(title, ownerGui := "") {
        options := this.State.AlwaysOnTopEnabled ? "+AlwaysOnTop" : ""
        if IsObject(ownerGui) {
            if options != ""
                options .= " "
            options .= "+Owner" ownerGui.Hwnd
        }
        return Gui(options, title)
    }

    ShowMessage(ownerGui, text, title, options := "") {
        if IsObject(ownerGui) {
            if options != ""
                options .= " "
            options .= "Owner" ownerGui.Hwnd
        }
        return MsgBox(text, title, options)
    }

    ShowInputBox(ownerGui, prompt, title, options := "", defaultValue := "") {
        if !IsObject(ownerGui)
            return InputBox(prompt, title, options, defaultValue)
        ownerGui.Opt("+OwnDialogs")
        try {
            return InputBox(prompt, title, options, defaultValue)
        } finally {
            ownerGui.Opt("-OwnDialogs")
        }
    }

    ApplyAlwaysOnTopToOpenWindows() {
        option := this.State.AlwaysOnTopEnabled ? "+AlwaysOnTop" : "-AlwaysOnTop"
        windows := [this.Main, this.Manager, this.Editor, this.CategoryEditorWindow, this.SettingsWindowObject]
        for window in windows {
            if IsObject(window)
                window.Gui.Opt(option)
        }
    }

    OnPersistenceStatus(status, message) {
        if IsObject(this.Main)
            this.Main.SetPersistenceStatus(status, message)
    }

    ConfigureGlobalHotkeys() {
        try Hotkey("^!Up", ObjBindMethod(this, "GlobalIncrement"), "Off T255")
        try Hotkey("^!Down", ObjBindMethod(this, "GlobalDecrement"), "Off T255")
        if this.State.GlobalHotkeysEnabled {
            Hotkey("^!Up", ObjBindMethod(this, "GlobalIncrement"), "On")
            Hotkey("^!Down", ObjBindMethod(this, "GlobalDecrement"), "On")
        }
    }

    GlobalIncrement(*) {
        this.Main.IncrementSelected()
    }

    GlobalDecrement(*) {
        this.Main.DecrementSelected()
    }

    OpenManager(ownerGui := "") {
        if IsObject(this.Manager) {
            this.Manager.Gui.Show()
            return
        }
        this.Manager := ManagerWindow(this, ownerGui)
        this.Manager.Show()
    }

    OpenCounterEditor(counterId := "", ownerGui := "") {
        if IsObject(this.Editor) {
            this.Editor.Gui.Show()
            return
        }
        this.Editor := CounterEditor(this, counterId, ownerGui)
        this.Editor.Show()
    }

    OpenCategoryEditor(categoryId := "", ownerGui := "") {
        if IsObject(this.CategoryEditorWindow) {
            this.CategoryEditorWindow.Gui.Show()
            return
        }
        this.CategoryEditorWindow := CategoryEditor(this, categoryId, ownerGui)
        this.CategoryEditorWindow.Show()
    }


    OpenSettings(ownerGui := "") {
        if IsObject(this.SettingsWindowObject) {
            this.SettingsWindowObject.Gui.Show()
            return
        }
        this.SettingsWindowObject := SettingsWindow(this, ownerGui)
        this.SettingsWindowObject.Show()
    }

    SetCounterValue(id, ownerGui) {
        if this.MaintenanceMode || id = "" || !this.State.Counters.Has(id) || this.State.Counters[id].Archived
            return
        counter := this.State.Counters[id]
        result := this.ShowInputBox(ownerGui, "新しい整数値を入力してください。", "値を設定", "", counter.Value)
        if result.Result != "OK"
            return
        try {
            value := Validators.ParseInteger(result.Value, "カウント値")
            this.Service.SetValue(id, value)
            this.RefreshAllWindows()
        } catch as err {
            this.ShowMessage(ownerGui, err.Message, "入力エラー", "Iconx")
        }
    }

    RefreshAllWindows() {
        this.SelectFallbackCounter()
        this.Main.RefreshList()
        if IsObject(this.Manager)
            this.Manager.Refresh()
        this.SaveSettingsSafely()
    }

    SelectFallbackCounter() {
        id := this.State.SelectedCounterId
        if id != "" && this.State.Counters.Has(id) && !this.State.Counters[id].Archived
            return
        active := this.State.ActiveCounters()
        this.State.SelectedCounterId := active.Length > 0 ? active[1].Id : ""
    }

    SaveSettingsSafely() {
        try {
            this.Persistence.SaveSettings(this.State)
        } catch as err {
            this.OnPersistenceStatus("error", "設定保存エラー: " err.Message)
        }
    }

    SetMaintenanceMode(enabled) {
        this.MaintenanceMode := enabled ? true : false
        this.Service.MutationsBlocked := this.MaintenanceMode
    }

    BeginStateReplacement() {
        this.SetMaintenanceMode(true)
        if !this.Persistence.FlushPendingSnapshot() {
            this.SetMaintenanceMode(false)
            throw AppError("未保存の現在状態を保存できないため完全削除を開始しません。")
        }
    }

    CloneCurrentStateForReplacement() {
        replacementState := AppState()
        replacementState.NextCategoryId := this.State.NextCategoryId
        replacementState.NextCounterId := this.State.NextCounterId
        replacementState.SelectedCounterId := this.State.SelectedCounterId
        replacementState.GlobalHotkeysEnabled := this.State.GlobalHotkeysEnabled
        replacementState.AlwaysOnTopEnabled := this.State.AlwaysOnTopEnabled
        for id, category in this.State.Categories
            replacementState.Categories[id] := category.Clone()
        for id, counter in this.State.Counters
            replacementState.Counters[id] := counter.Clone()
        return replacementState
    }


    StageReplacementAndReload(replacementState) {
        snapshot := this.Persistence.BuildSnapshot(replacementState)
        settings := this.Persistence.BuildSettings(replacementState)
        this.Persistence.StageStateReplacement(snapshot, settings)
        Reload()
        ExitApp(0)
    }

    PurgeCounterAndReload(counterId) {
        counter := this.Service.GetCounter(counterId)
        if !counter.Archived
            throw AppError("完全削除はアーカイブ済みカウンターだけが対象です。")
        this.BeginStateReplacement()
        try {
            replacementState := this.CloneCurrentStateForReplacement()
            replacementState.Counters.Delete(counterId)
            if replacementState.SelectedCounterId = counterId
                replacementState.SelectedCounterId := ""
            active := replacementState.ActiveCounters()
            if replacementState.SelectedCounterId = "" && active.Length > 0
                replacementState.SelectedCounterId := active[1].Id
            this.StageReplacementAndReload(replacementState)
        } catch as err {
            this.SetMaintenanceMode(false)
            throw err
        }
    }

    PurgeCategoryAndReload(categoryId) {
        category := this.Service.GetCategory(categoryId)
        if !category.Archived
            throw AppError("完全削除はアーカイブ済みカテゴリだけが対象です。")
        this.BeginStateReplacement()
        try {
            replacementState := this.CloneCurrentStateForReplacement()
            replacementState.Categories.Delete(categoryId)
            for id, counter in replacementState.Counters {
                if counter.CategoryId = categoryId
                    counter.CategoryId := ""
            }
            this.StageReplacementAndReload(replacementState)
        } catch as err {
            this.SetMaintenanceMode(false)
            throw err
        }
    }

    Exit() {
        ExitApp(0)
    }

    OnExit(exitReason, exitCode) {
        ok := this.Persistence.FlushPendingSnapshot()
        if ok {
            try {
                this.Persistence.SaveSettings(this.State)
            } catch as err {
                this.OnPersistenceStatus("error", "終了時設定保存エラー: " err.Message)
            }
        }
    }
}

app := TallyApp()
app.Run()
