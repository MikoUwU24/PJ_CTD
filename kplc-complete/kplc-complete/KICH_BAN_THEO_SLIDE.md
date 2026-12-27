# Kịch bản thuyết trình theo slide

Đi kèm `Slide_RISCV_KPL_HUST_FINAL.pptx`, 12 slide. Đoạn có vạch bên trái là lời nói. **Chỉ vào** là chỗ cần trỏ trên slide. **Hàm** là nơi mở mã nếu thầy cô hỏi.

Tên hàm và hành vi lấy từ mã nguồn ở `github.com/PhanKhanhVu/kpl-riscv`, commit `085d79f`. Đây là một trình biên dịch khác với V1, V2, V3 trong thư mục này; bảng so sánh nằm ở cuối file.

## Cần sửa trên slide trước khi trình bày

| Slide | Đang ghi | Nên sửa thành | Căn cứ |
|---|---|---|---|
| 7 | "lưu **&x**, giá trị y=29, giá trị x=17 vào 3 ô scratch" | "lưu **&y**, ..." | Ngay dòng lệnh trên slide: `addi t1,s0,-20` rồi cất vào `-120`. Ô `-20(s0)` là `y` |
| 7 | "Nạp **&x** từ -120, lấy 29 ở -124 → sw vào x; lấy 17 ở -128 → sw vào y" | "Lấy 29 ở -124 → sw vào x (&x còn trong t0); nạp **&y** từ -120, lấy 17 ở -128 → sw vào y" | `compileAssignSt`: địa chỉ đầu tiên giữ trong thanh ghi, chỉ các địa chỉ sau mới cất ra ô nhớ |
| 8 | `-120(s0)`: "scratch: **&x**" | "scratch: **&y**" | Như trên |
| 3 | "t0–t5, a0–a5, s1–s11: **24** thanh ghi" | Danh sách này chỉ có 23 | 6 + 6 + 11 = 23. Mảng `regs` trong `codegen.c` có thêm `t6` |
| 9 | Ảnh: `example4 [4 \| 2 \| 3 \| 1]` | Chạy lại và chụp ảnh mới | Với đầu vào hiện có trong `test-riscv.ps1` (3, 1, 2, 3), kết quả phải là `1 \| 2 \| 3 \| 1` |

---

## Slide 1. Mở đầu

> Em chào thầy cô và các bạn. Em là Phan Khánh Vũ, hôm nay em trình bày bài sinh mã RISC-V cho ngôn ngữ KPL.
>
> KPL là một ngôn ngữ nhỏ, giống Pascal. Trình biên dịch gốc của môn học dịch KPL sang mã của một máy ảo ngăn xếp. Bài của em bỏ máy ảo đó: chương trình KPL được dịch thẳng ra hợp ngữ RISC-V, và chạy trên bộ mô phỏng RARS.

**Chỉ vào:** dãy ô từ trái sang phải: file `.kpl`, `kplc`, file `.s`, RARS, kết quả.

> Em sẽ đi theo thứ tự: luồng biên dịch, khung ngăn xếp và thanh ghi, rồi mới tới cách dịch biểu thức, câu lệnh, và cuối cùng là một ví dụ hoàn chỉnh.

## Slide 2. Luồng biên dịch

**Chỉ vào:** bốn khối bên trái, lần lượt từ 1 đến 4.

> Chương trình đi qua bốn chặng.
>
> Chặng một, `scanner` cắt văn bản thành các token, tức là các từ có nghĩa: từ khóa, tên, số, dấu.
>
> Chặng hai, `parser` nhận token và nhận ra cấu trúc câu. Cùng lúc đó, bảng ký hiệu cho biết mỗi biến nằm ở đâu, và phần ngữ nghĩa kiểm tra kiểu có khớp không.
>
> Chặng ba, `codegen` chọn thanh ghi và sinh lệnh RISC-V.
>
> Chặng bốn, `instructions` giữ các dòng lệnh trong bộ đệm, gắn nhãn, điền đích nhảy, rồi ghi ra file `.s`.
>
> Điểm cần nhớ là không có mã trung gian. Parser hiểu tới đâu thì gọi bộ sinh mã tới đó.

**Hàm:** `main` gọi `initCodeBuffer`, `compile`, rồi `serialize`. Bên trong, `compileProgram` → `compileBlock` → `compileStatement`. Ghi file ở `serializeAssembly`.

**Chuyển ý**

> Muốn sinh được lệnh, trước hết phải biết biến nằm ở đâu và thanh ghi nào làm việc gì.

## Slide 3. Khung ngăn xếp và thanh ghi

**Chỉ vào:** bảng bố trí khung, từ trên xuống.

> Mỗi lần gọi hàm, chương trình cấp một vùng nhớ riêng gọi là khung. Thanh ghi `s0` trỏ tới đầu khung. Mọi thứ trong khung được tìm bằng khoảng cách tới `s0`, và khung lớn dần về phía địa chỉ thấp nên các khoảng cách là số âm.
>
> Bốn ô đầu có nhiệm vụ cố định. Ô 0 chứa kết quả hàm. Ô kế tiếp là dynamic link: khung của **nơi gọi**, để khi xong thì quay về đúng chỗ. Rồi tới địa chỉ trở về. Cuối cùng là static link: khung của **phạm vi bao ngoài theo khai báo**, dùng để tìm biến bên ngoài.
>
> Hai liên kết này dễ nhầm. Dynamic link trả lời "ai gọi tôi". Static link trả lời "tôi được khai báo bên trong ai".
>
> Sau bốn ô đó là tham số, rồi biến cục bộ, rồi vùng dành cho thanh ghi phải cất tạm.

**Chỉ vào:** bảng thanh ghi.

> Về thanh ghi: phần lớn dùng để tính biểu thức. Đối số truyền qua `a0`, `a2`, `a4`, `a5`. Còn `a1` và `a3` mang dynamic link và static link khi gọi hàm. `t6` làm chỗ nháp để tính địa chỉ.

**Chỉ vào:** đoạn Prologue / Epilogue.

> Đoạn đầu hàm làm ba việc: đặt `s0`, hạ `sp` để lấy chỗ, rồi cất địa chỉ trở về, hai liên kết và đối số vào khung. Đoạn cuối làm ngược lại: nạp lại hai giá trị cũ, trả `sp` về chỗ cũ, rồi nhảy về nơi gọi. Số 220 chỉ là ví dụ, mỗi hàm có kích thước khung riêng.

**Hàm**

| Việc | Hàm |
|---|---|
| Cấp vị trí cho biến lúc khai báo | `declareObject` (`symtab.c`) |
| Đầu hàm | `genBlockFrame` |
| Điền kích thước khung khi đã biết | `updateFrameSize` |
| Cuối thủ tục, cuối hàm | `genEP`, `genEF` |
| Đi theo static link | `computeNestedLevel`, `baseAddr` |

> Kích thước khung chỉ biết được sau khi dịch xong thân hàm, nên lúc đầu để chỗ trống, cuối cùng mới điền.

## Slide 4. Từ biểu thức KPL sang lệnh RISC-V

> Quy tắc chung: dịch xong một biểu thức thì kết quả của nó nằm trong một thanh ghi, và hàm sinh mã trả về số hiệu của thanh ghi đó. Với phép toán hai ngôi: dịch vế trái, dịch vế phải, rồi sinh một lệnh tính trên hai thanh ghi.
>
> Độ ưu tiên đến từ cấu trúc parser: nhân chia được xử lý ở tầng sâu hơn cộng trừ nên được sinh mã trước.

```text
compileExpression      dấu ở đầu        → genNeg
  compileExpression2
    compileTerm
      compileFactor    số, biến, hàm    → genConst, genVariableValue, genCallFunction
      compileTerm2     * và /           → genMul, genDiv
    compileExpression3 + và -           → genAdd, genSub
```

**Chỉ vào:** bảy lệnh của `z := x + y`.

> Áp dụng vào `z := x + y`. Lệnh đầu lấy địa chỉ của z. Hai lệnh tiếp lấy giá trị x: tính địa chỉ, rồi nạp. Hai lệnh nữa lấy giá trị y. Một lệnh cộng, và một lệnh ghi vào z. Địa chỉ của z được tính trước vì z đứng bên trái, parser gặp nó đầu tiên.

**Chỉ vào:** phần `allocReg`.

> `allocReg` tìm một thanh ghi đang rảnh. Tính xong thì `freeReg` trả lại. Trước khi gọi hàm, `spillAll` cất các thanh ghi đang dùng vào khung, gọi xong `restoreAll` nạp lại, vì hàm được gọi cũng dùng chính các thanh ghi đó.

*Nói tới đây là đủ. Đừng khẳng định biểu thức dùng quá 24 thanh ghi vẫn chạy đúng, xem câu hỏi 4 ở phần hỏi đáp.*

**Hàm:** `compileAssignSt` → `compileLValue` → `compileExpression` → `genStore`. Bên trong: `allocReg`, `addrIn` (lấy địa chỉ), `valueIn` (lấy giá trị), `binop` (phép hai ngôi).

## Slide 5. Điều kiện, nhánh và vòng lặp

**Chỉ vào:** bảng ánh xạ.

> RISC-V chỉ có sẵn lệnh "nhỏ hơn" là `slt`. Năm phép so sánh còn lại được ghép từ vài lệnh. So sánh bằng thì dùng `xor`: hai số giống nhau cho ra 0, rồi `seqz` đổi 0 thành 1. "Nhỏ hơn hoặc bằng" thì hỏi ngược lại "b có nhỏ hơn a không", rồi đảo kết quả.
>
> Dù phép nào, kết quả cũng là 1 nếu đúng, 0 nếu sai. Sau đó `beqz` nhảy khi kết quả bằng 0, tức là khi điều kiện sai.

**Chỉ vào:** khuôn IF và WHILE.

> Với IF, điều kiện sai thì nhảy qua phần THEN. Với WHILE, cuối thân có lệnh nhảy ngược lên để kiểm tra lại.
>
> Có một vấn đề: lúc sinh lệnh nhảy thì chưa biết đích, vì chưa đọc tới. Cách giải quyết là ghi lệnh tạm, nhớ dòng đó, tới nơi thì quay lại điền. Nhãn lấy theo số dòng nên không bao giờ trùng.
>
> FOR phức tạp hơn một chút: địa chỉ biến đếm và giới hạn được cất vào ô nhớ, vì thân vòng lặp có thể dùng hết các thanh ghi.

**Hàm:** `compileCondition` → `genCompare`; `compileIfSt`, `compileWhileSt`, `compileForSt`; nhảy tạm ở `genFJ`, `genJ`; điền đích ở `updateFJ`, `updateJ`.

## Slide 6. Vào ra

> Để đọc hay in, chương trình nhờ RARS bằng lệnh `ecall`. Thanh ghi `a7` nói muốn làm gì, `a0` chứa dữ liệu.

**Chỉ vào:** dòng `WRITEI`, rồi dòng `READI`.

> Muốn in số: đặt `a7` bằng 1, đưa số vào `a0`, gọi `ecall`. Muốn đọc số: đặt `a7` bằng 5, gọi `ecall`, kết quả nằm ở `a0`, rồi chép sang thanh ghi của biểu thức.
>
> Ưu điểm là ngắn, không cần hàm phụ. Nhược điểm là phụ thuộc cách đọc của RARS: đọc theo dòng, và dừng nếu hết dữ liệu.

**Hàm:** `genWriteInt`, `genWriteChar`, `genWriteLn`; `genReadInt` và `genReadChar` đều gọi `helperEcall`. Kết thúc chương trình ở `genHL`.

## Slide 7. Ví dụ hoàn chỉnh: swap

> Bây giờ ghép tất cả lại bằng một chương trình. x bằng 17, y bằng 29, đổi chỗ, rồi in ra.

**Chỉ vào:** hàng đầu của bảng.

> Mỗi phép gán hằng gồm ba lệnh: lấy địa chỉ, nạp hằng, ghi.

**Chỉ vào:** hàng `x, y := y, x`.

> Dòng hoán đổi là phần thú vị nhất. Nếu gán lần lượt, x nhận 29 trước, giá trị 17 mất luôn, và y cũng thành 29. Nên phải tính hết vế phải trước rồi mới ghi.
>
> Địa chỉ của x được giữ trong thanh ghi `t0`. Ba thứ còn lại cất vào ba ô tạm: địa chỉ của y ở -120, giá trị 29 ở -124, giá trị 17 ở -128.

**Chỉ vào:** hàng "Ghi ngược".

> Sau đó mới ghi: lấy 29 ghi vào x qua `t0`. Rồi nạp địa chỉ của y từ ô -120, lấy 17 ghi vào y.
>
> Kết quả in ra 29 rồi 17.

**Hàm:** nhánh gán nhiều biến trong `compileAssignSt`. Các địa chỉ từ biến thứ hai cất ở `addrSlots`, các giá trị cất ở `valSlots`.

## Slide 8. Gọi hàm, tham biến và mảng

**Chỉ vào:** bảng khung bên trái, lướt nhanh.

> Đây là khung của chương trình swap vừa rồi, với x, y và ba ô tạm.

**Chỉ vào:** bảng so sánh bên phải.

> Có hai cách đổi chỗ. Cách một là gán song song như vừa thấy. Cách hai là viết thủ tục với tham số `var`. Khi đó nơi gọi không truyền giá trị mà truyền **địa chỉ** của biến. Trong thủ tục, muốn đọc phải nạp hai lần: lần một lấy địa chỉ, lần hai lấy giá trị ở đó. Khi ghi thì ghi thẳng vào biến của nơi gọi.

**Chỉ vào:** phần quy ước gọi hàm.

> Một lần gọi diễn ra như sau: cất các thanh ghi đang dùng, đưa đối số vào thanh ghi, chừa một ô cho kết quả, truyền hai liên kết, rồi `jal`. Quay về thì nạp lại các thanh ghi, và lấy kết quả từ ô vừa chừa.
>
> Với mảng, địa chỉ phần tử bằng địa chỉ đầu cộng chỉ số nhân kích thước. Hệ số mang dấu âm vì khung lớn dần xuống dưới.

**Hàm**

| Việc | Hàm |
|---|---|
| Chuẩn bị và gọi | `compileArguments` → `setupCall` |
| Gọi thủ tục, gọi hàm | `genCallProcedure`, `genCallFunction` |
| Tham số `var` | `compileArgument` gọi `compileLValue` thay cho `compileExpression` |
| Phần tử mảng | `compileIndexes` → `genArrayElementAddress` |

## Slide 9. Chạy thử

**Chỉ vào:** ảnh bên trái, dòng 29 và 17.

> Đây là kết quả trên RARS. File `.s` chạy ngay, không sửa tay. Chương trình in 29, 17 đúng như phân tích.
>
> File có 61 dòng, ứng với 52 lệnh máy, tức 208 byte.

**Chỉ vào:** cột PASS bên phải.

> Để kiểm chứng, mỗi chương trình được chạy hai lần: một lần trên RARS, một lần trên máy ảo gốc, rồi so kết quả. Mười chương trình đều khớp.

**Nếu demo trực tiếp**

```powershell
.\kplc.exe tests\swap.kpl out\swap.s
java -jar tools\rars1_6.jar nc out\swap.s
powershell -ExecutionPolicy Bypass -File test-riscv.ps1
```

Trước buổi demo, kiểm tra có đủ `kplc.exe`, `kplrun.exe` và `tools\kplc-orig\kplc.exe`. Thiếu file cuối, script vẫn tính là đạt mà **không so sánh gì**; lúc đó dòng in ra bắt đầu bằng `RARS` thay vì `OK`.

## Slide 10. Bảo toàn ngữ nghĩa

> Dịch đúng nghĩa là chương trình mới phải cho kết quả giống máy ảo gốc, kể cả ở những chỗ lạ.

**Chỉ vào:** ô 1 và ô 2, nói cùng nhau.

> Ví dụ rõ nhất là `example4`. Hàm `SUM` trong đó tính tổng nhưng quên gán kết quả. Máy ảo gốc in ra 1, không phải 6. Số 1 đến từ đâu? Đó là kết quả của điều kiện WHILE ngay trước, còn sót lại ở đúng ô mà hàm dùng làm ô kết quả. Để khớp, mã sinh ra không xóa ô kết quả, và ghi điều kiện vào đúng ô đó sau mỗi lần kiểm tra.

**Chỉ vào:** ô 3 và ô 4.

> Hai quy ước còn lại đã nói ở trên: tham số `var` truyền bằng địa chỉ, và thanh ghi đang dùng phải được cất trước khi gọi hàm.

**Hàm:** `genFJ` (dòng `sw ..., -4(sp)`), `genBlockFrame`, `compileArgument`, `spillAll`, `restoreAll`.

## Slide 11. Phân công AI và sinh viên

> Em có dùng AI để sinh mã ban đầu. Phần của em là rà soát ngữ nghĩa, chạy đối chiếu và sửa lỗi.

**Chỉ vào:** chọn hai hàng, không đọc cả bảng.

> Em lấy hai ví dụ. Ở phần gọi hàm, bản đầu làm hỏng các thanh ghi đang dùng sau khi gọi, nên phải thêm bước cất và nạp lại. Ở phần vào ra, bản đầu viết theo quy ước của trình mô phỏng Venus, phải sửa sang RARS dùng `a7`.
>
> Nội dung trao đổi với AI nằm ở phụ lục B của báo cáo.

*Chỉ nói phần này nếu đúng với những gì bạn đã làm. Nên chọn hai lỗi mà bạn giải thích được tường tận.*

## Slide 12. Kết luận

> Tóm lại, trình biên dịch dịch thẳng KPL sang RISC-V, chạy được trên RARS không cần sửa tay, và khớp máy ảo gốc ở mười chương trình thử.
>
> Về hạn chế, mỗi hàm nhận tối đa bốn tham số, việc cấp thanh ghi còn đơn giản, và chưa xử lý đọc quá cuối dữ liệu. Hướng tiếp theo là cấp thanh ghi theo thời gian sống của giá trị, tức là biết khi nào một giá trị không còn cần nữa.
>
> Em cảm ơn thầy cô và các bạn đã lắng nghe. Em sẵn sàng trả lời câu hỏi.

---

## Hỏi đáp dự kiến

Câu 3 đến câu 6 dựa trên việc đọc mã, chưa chạy thử. Nên tự thử trước buổi trình bày.

**1. Vì sao cần cả dynamic link lẫn static link?**
> Dynamic link để quay về nơi gọi. Static link để tìm biến ở phạm vi bao ngoài. Khi hai thủ tục cùng cấp gọi nhau, nơi gọi và phạm vi bao ngoài là hai khung khác nhau.

**2. Vì sao không có `example3` trong mười bài test?**
> `example3` đọc bốn ký tự. Bộ test chạy không có dữ liệu cho nó, mà `ecall` đọc của RARS dừng khi hết dữ liệu, nên em không đưa vào.

**3. Giới hạn sau `TO` được tính mấy lần?**
> Tính lại ở mỗi vòng, vì nhãn quay lại nằm trước phần tính giới hạn. Cách này theo đúng trình biên dịch gốc.

**4. Biểu thức cần nhiều hơn 24 thanh ghi thì sao?**
> Đây là hạn chế. `allocReg` cất giá trị cũ ra khung rồi giao thanh ghi cho giá trị mới, nhưng sau đó quên vị trí đã cất, nên giá trị cũ không được nạp lại. Biểu thức quá sâu có thể cho kết quả sai. Các bài test không chạm tới mức này.

**5. `t6` vừa là chỗ nháp vừa nằm trong danh sách cấp phát, có xung đột không?**
> Có thể. `t6` đứng thứ bảy trong danh sách, nên khi đang giữ sáu giá trị và cần thêm một thanh ghi thì nó sẽ được cấp. Nếu sau đó đọc biến của phạm vi ngoài, `t6` bị ghi đè. Cách sửa là bỏ `t6` khỏi danh sách cấp phát.

**6. Hàm có hơn bốn tham số thì sao?**
> Chưa hỗ trợ, và trình biên dịch cũng chưa báo lỗi. Nên thêm kiểm tra và thông báo.

**7. `- a + b` được hiểu thế nào?**
> Là `-(a + b)`, vì parser đổi dấu sau khi tính xong cả dãy cộng trừ. Quy tắc này có sẵn từ parser gốc.

**8. "Khớp 100%" nghĩa là so sánh thế nào?**
> So nội dung in ra sau khi bỏ dòng trống, khoảng trắng cuối dòng và dòng thông báo thoát của hai công cụ.

## Phụ lục: bản trên slide so với V1, V2, V3

Dùng khi có người hỏi về các cách làm khác. Chi tiết ở `KICH_BAN_GIAI_THICH_VERSION.md`.

| | Bản trên slide | V1 | V2, V3 |
|---|---|---|---|
| Mã trung gian | Không | Bytecode của máy ảo | Không |
| Toán hạng | Hàm sinh mã trả về số hiệu thanh ghi | Luôn ở bộ nhớ | Ngăn xếp, phần trên cùng nằm trong 3 hoặc 24 thanh ghi |
| Hàm sinh phép hai ngôi | `binop` | `emitBinary` | `genBinary` |
| Truyền đối số | Thanh ghi `a0`, `a2`, `a4`, `a5`, tối đa 4 | Qua ngăn xếp | Qua ngăn xếp |
| Ô kết quả của khung | `0(s0)` | `0(s0)` | `-4(s0)` |
| Đích nhảy | Điền lại sau, `updateJ`, `updateFJ` | Điền lại sau, trên bytecode | Nhãn đặt trước, `genPlaceLabel` |
| Kiểm tra tràn ngăn xếp, chia cho 0 | Không | Có | Có |
| Gán song song, toán tử `SUM` | Có | Không | Không |
