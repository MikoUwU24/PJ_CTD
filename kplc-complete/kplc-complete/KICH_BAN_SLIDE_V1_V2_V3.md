# Kịch bản và giải thích cho slide "Sinh mã RISC-V cho ngôn ngữ KPL"

Slide: https://claude.ai/artifact/DWPaaFNugWrxV8sKTyqVsv

Mỗi slide có ba phần:

- **Chỉ vào:** chỗ cần trỏ trên màn hình.
- **Lời nói:** đọc gần như nguyên văn được, giống ghi chú trong slide.
- **Giải thích:** dành cho người trình bày, để hiểu sâu và trả lời câu hỏi. Không cần đọc lên.

Nếu thiếu thời gian, ưu tiên slide 4, 6, 9 và 11. Có thể lướt nhanh slide 8 và 12.

---

## Slide 1. Sinh mã RISC-V cho ngôn ngữ KPL

**Chỉ vào:** dãy bốn ô từ trái sang phải, từ file `.kpl` đến RARS.

### Lời nói

> Em chào thầy cô và các bạn. Hôm nay em trình bày bài sinh mã RISC-V cho ngôn ngữ KPL.
>
> KPL là một ngôn ngữ nhỏ, giống Pascal. Trình biên dịch gốc dịch KPL sang mã của một máy ảo ngăn xếp. Bài này đưa KPL sang hợp ngữ RISC-V để chạy trên bộ mô phỏng RARS.
>
> Bài có ba version. Cả ba nhận cùng chương trình KPL và cho cùng kết quả, nhưng sinh mã theo ba cách khác nhau.
>
> Em sẽ đi theo thứ tự: luồng biên dịch, khung ngăn xếp, quy ước thanh ghi, rồi mới tới cách một biểu thức trở thành lệnh RISC-V.

### Giải thích

**Các từ cần nắm**
- **Hợp ngữ:** dạng chữ của lệnh máy, mỗi dòng gần như là một lệnh của bộ xử lý.
- **RV32IM:** RISC-V 32 bit, có phép tính số nguyên (I) và nhân chia (M).
- **RARS:** chương trình giả làm bộ xử lý RISC-V, để chạy file `.s` trên máy thường.
- **Máy ảo ngăn xếp:** chương trình `kplrun`, chạy bytecode do trình biên dịch gốc sinh ra.

**Vì sao có ba version?** Mỗi bản sửa điểm yếu của bản trước: V1 để có kết quả đúng, V2 để bớt đọc ghi bộ nhớ, V3 để xem thêm thanh ghi thì được thêm bao nhiêu.

---

## Slide 2. Luồng biên dịch

**Chỉ vào:** hàng ô phía trên trước, sau đó ba cột V1, V2, V3.

### Lời nói

> Chương trình đi qua bốn chặng. Bộ từ vựng cắt văn bản thành các từ có nghĩa, gọi là token. Parser nhận ra cấu trúc câu. Bảng ký hiệu và phần ngữ nghĩa cho biết biến nằm ở đâu và kiểu có khớp không. Cuối cùng là sinh mã.
>
> Không có cây cú pháp nào được dựng. Parser đọc chương trình một lần, hiểu tới đâu thì gọi hàm sinh mã tới đó.
>
> Ba version khác nhau từ đây. Version 1 sinh bytecode của máy ảo cho cả chương trình, rồi mới dịch bytecode đó sang RISC-V. Version 2 và 3 bỏ bước giữa, in thẳng RISC-V.
>
> Vì sinh mã ngay trong lúc còn đang đọc, version 2 và 3 ghi vào file tạm trước. Nếu chương trình nguồn có lỗi, file kết quả cũ không bị đụng tới.
>
> Muốn sinh được lệnh, trước hết phải biết biến nằm ở đâu. Đó là khung ngăn xếp.

### Giải thích

**Hiểu sâu hơn**
- **Token** là một "từ" của chương trình. `X := 2 + 3` gồm năm token: `X`, `:=`, `2`, `+`, `3`.
- **Bytecode** là lệnh dành cho máy ảo, như `LC 2` (đẩy số 2) hay `AD` (cộng hai số trên cùng). `CodeBlock` là mảng chứa các lệnh đó.
- V1 duyệt `CodeBlock` hai lần. Lần đầu kiểm tra đích nhảy và đánh dấu đầu hàm. Lần hai mới in RISC-V.
- V2, V3 ghi vào file tạm vì mã được in ngay khi đang đọc. Lỗi ở dòng cuối thì các dòng đầu đã in rồi.

**Mở mã ở đâu:** `writeRiscvCode` (`codegen_riscv.c:347`), `main_riscv_version_2.c`.

**Có thể bị hỏi:** *Không có cây cú pháp thì mất gì?* Khó tối ưu, vì lúc sinh mã chỉ biết phần đã đọc. Đổi lại chương trình đơn giản và chỉ đọc nguồn một lần.

---

## Slide 3. Ngữ nghĩa khung ngăn xếp

**Chỉ vào:** bảng bên trái, đọc cột "Nội dung" trước rồi mới tới hai cột địa chỉ. Sau đó chỉ ô "Hai liên kết dễ nhầm".

### Lời nói

> Mỗi lần gọi hàm, chương trình cần một vùng nhớ riêng cho lần gọi đó. Vùng này gọi là khung. Thanh ghi s0 trỏ tới khung hiện tại.
>
> Bốn ô đầu có nhiệm vụ cố định: kết quả của hàm, dynamic link, địa chỉ trở về, và static link. Sau đó là tham số rồi tới biến cục bộ.
>
> Dynamic link trả lời câu "ai gọi tôi". Static link trả lời câu "tôi được khai báo bên trong ai". Khi hai thủ tục cùng cấp gọi nhau, hai câu trả lời này khác nhau, nên phải lưu cả hai.
>
> Vị trí của biến được quyết định ngay lúc biên dịch, trong hàm declareObject, và dùng chung cho cả ba version. Thứ tự ô cũng giống nhau. Chỗ khác là hướng: version 1 tự tạo vùng nhớ và cho ngăn xếp lớn lên, version 2 và 3 dùng sp của RISC-V và lớn xuống.

### Giải thích

**Đọc bảng thế nào**
- `-20(s0)` nghĩa là "ô nhớ ở địa chỉ `s0` trừ 20". Mỗi ô rộng 4 byte.
- Tham số đầu tiên là ô 4. V2: 4 × 4 + 4 = 20, nên là `-20(s0)`. V1: 4 × 4 = 16, nên là `16(s0)`.

**Ví dụ phân biệt hai liên kết:** trong `example9`, `psum2` gọi `psum1`, cả hai đều khai báo trong `fsum`. Dynamic link của `psum1` trỏ tới `psum2`, vì nó gọi. Static link của `psum1` trỏ tới `fsum`, vì đó là nơi khai báo.

**Vì sao mỗi lần gọi cần khung riêng?** Để đệ quy chạy được. `F(3)` gọi `F(2)` thì hai lần gọi có hai biến `n` khác nhau, không đè lên nhau.

**Mở mã ở đâu:** `declareObject` (`symtab.c`), `emitScopeFrame` (`codegen_riscv.c:37`, `codegen_riscv_version_2.c:168`).

---

## Slide 4. Quy ước thanh ghi

**Chỉ vào:** hàng "Giữ toán hạng (cache)". Đây là hàng quan trọng nhất của cả bài.

### Lời nói

> Thanh ghi là các ô chứa nằm ngay trong bộ xử lý. RISC-V có 32 thanh ghi, và mỗi version chia việc cho chúng theo một cách.
>
> Hàng quan trọng nhất là hàng giữ toán hạng. Toán hạng là giá trị đang chờ được tính. Version 1 để tất cả trong bộ nhớ. Version 2 giữ ba giá trị trên cùng trong thanh ghi. Version 3 giữ tới 24.
>
> Vì sao 24 mà không phải 32? Tám thanh ghi đã có việc riêng: zero, ra, sp, gp, tp, s0, s2 và s3.
>
> Version 3 dùng ra làm chỗ nháp được, vì mỗi hàm cất ra vào khung ngay lệnh đầu tiên và nạp lại trước khi quay về.
>
> Nhóm thanh ghi được dùng xoay vòng. Khi đầy, giá trị nằm sâu nhất bị cất ra bộ nhớ, vì theo luật ngăn xếp nó được dùng muộn nhất.
>
> Cache phải ghi hết ra bộ nhớ ở những chỗ mà phần mã sau không thể biết thanh ghi đang giữ gì, như lời gọi hàm và điểm rẽ nhánh.

### Giải thích

**Hiểu sâu hơn**
- **Cache** ở đây không phải bộ nhớ đệm của phần cứng. Nó chỉ là cách trình biên dịch nhớ "giá trị nào đang ở thanh ghi nào".
- Trình biên dịch theo dõi bằng hai biến: `cachedOperands` (đang giữ bao nhiêu giá trị) và `oldestOperandRegister` (giá trị sâu nhất ở đâu). Hai biến này chỉ có lúc biên dịch.
- **Spill** là cất một giá trị ra bộ nhớ để lấy chỗ. **Flush** là cất tất cả.
- `push`, `pop`, `peek` là ba thao tác ngăn xếp: đặt lên, lấy ra, nhìn mà không lấy.

**Vì sao phải flush ở chỗ rẽ nhánh?** Hai đường có thể cùng dẫn tới một nhãn. Nếu đường này để giá trị ở `t3`, đường kia ở `t4`, mã sau nhãn không biết tìm ở đâu. Ghi hết ra bộ nhớ thì đường nào tới cũng giống nhau.

**Mở mã ở đâu:** `pushOperand` (`codegen_riscv_version_2.c:109`), `popOperand` (`:128`), `flushOperands` (`:43`); mảng `operandRegisters` ở `codegen_riscv_version_3.c`.

---

## Slide 5. Từ biểu thức KPL sang lệnh RISC-V

**Chỉ vào:** cây hàm bên trái từ trên xuống, rồi so hai cột "V1 in bằng" và "V2, V3 in bằng".

### Lời nói

> Mọi biểu thức tuân theo một quy tắc: chạy xong biểu thức thì đỉnh ngăn xếp có thêm đúng một giá trị, là kết quả của nó.
>
> Từ đó có cách làm phép toán hai ngôi: sinh mã cho vế trái, sinh mã cho vế phải, rồi sinh lệnh tính. Biểu thức dài tới đâu cũng chỉ lặp lại quy tắc này.
>
> Độ ưu tiên đến từ cấu trúc của parser. Nhân chia được xử lý ở tầng sâu hơn cộng trừ, nên được sinh mã trước. Không cần bảng ưu tiên nào.
>
> Bên phải là các hàm thực hiện. Cột "Lời gọi" giống nhau ở cả ba version, vì parser gọi cùng những tên hàm đó. Khác nhau ở việc hàm đó làm gì. Trong version 1, nó chỉ thêm một lệnh bytecode, rồi emitInstruction mới in RISC-V. Trong version 2 và 3, nó in RISC-V ngay.
>
> Địa chỉ trên ngăn xếp là số thứ tự ô, không phải địa chỉ byte. Nhờ vậy parser tính vị trí phần tử mảng mà không cần biết ngăn xếp lớn về phía nào.

### Giải thích

**Đi thử với `2 + 3 * 4`**
1. `compileTerm` đọc `2`, sinh `genLC(2)`.
2. Gặp `+`, `compileExpression3` gọi `compileTerm` để đọc vế phải.
3. `compileTerm` đọc `3`, thấy `*`, đọc tiếp `4`, sinh `genLC(3)`, `genLC(4)`, `genML`.
4. Quay lại `compileExpression3`, lúc này mới sinh `genAD`.

Phép nhân được sinh trước phép cộng, nên kết quả là 14.

**Địa chỉ là số thứ tự ô:** V1 đổi ô *i* thành byte `s2 + 4i`, V2 và V3 thành `s2 - 4i - 4`. Parser không cần biết điều này.

**Có thể bị hỏi:** *`- 2 + 3` ra bao nhiêu?* Ra -5. Parser đổi dấu sau khi tính xong cả dãy cộng trừ, nên hiểu thành `-(2 + 3)`. Cả ba version đều vậy.

**Mở mã ở đâu:** `compileExpression` (`parser.c:680`), `emitInstruction` (`codegen_riscv.c:116`), `genBinary` (`codegen_riscv_version_2.c:274`).

---

## Slide 6. Cùng một phép cộng, ba cách sinh

**Chỉ vào:** dòng in đậm `add` ở mỗi cột, rồi các dòng `lw`, `sw` thừa của V1.

### Lời nói

> Đây là chỗ thấy rõ nhất sự khác nhau. Cùng là phép cộng 2 với 3.
>
> Version 1 sinh năm lệnh, nhưng chỉ một lệnh thật sự cộng. Phí nhất là số 3: lệnh ngay trước vừa có nó trong thanh ghi, đem ghi ra bộ nhớ, rồi lệnh này nạp trở lại. Version 1 dịch từng lệnh bytecode một cách độc lập, nên không biết lệnh trước để lại gì.
>
> Version 2 nhớ được giá trị nào đang ở thanh ghi nào. Số 2 ở t4, số 3 ở t5, nên cộng luôn. Còn t3 đang giữ địa chỉ của X, chờ đến lúc gán.
>
> Version 3 sinh ra y hệt ở ví dụ này, vì chỉ cần ba thanh ghi. Khác biệt của version 3 chỉ xuất hiện khi biểu thức sâu hơn, lát nữa em sẽ cho xem.
>
> Các con số bên dưới là số lệnh đã chạy của cả chương trình, gồm cả phần khởi tạo và in kết quả.

### Giải thích

**Đọc từng lệnh của V1**

| Lệnh | Nghĩa |
|---|---|
| `lw t0, -8(s1)` | nạp số 2 từ bộ nhớ |
| `lw t1, -4(s1)` | nạp số 3 từ bộ nhớ |
| `addi s1, s1, -4` | ngăn xếp bớt một ô |
| `add t0, t0, t1` | cộng |
| `sw t0, -4(s1)` | ghi 5 lên đỉnh ngăn xếp |

**Lưu ý khi so sánh:** cột V1 chỉ có lệnh cộng. Hai lệnh nạp hằng 2 và 3 của V1 nằm ở phần trước, không có trên slide. Cột V2, V3 thì có cả hai lệnh `li`. Vì vậy đừng nói "5 lệnh so với 3 lệnh"; hãy dùng con số cả chương trình: 52, 35, 35.

**Có thể bị hỏi:** *Vì sao kết quả nằm ở `t4` mà không phải `t3`?* `t3` đang giữ địa chỉ của `X`. Vế trái ở `t4`, và kết quả ghi đè lên vế trái.

---

## Slide 7. Điều kiện, nhánh và vòng lặp

**Chỉ vào:** bảng so sánh, dừng ở hàng `a = b` và `a >= b`. Sau đó đi theo khuôn IF, WHILE.

### Lời nói

> RISC-V có sẵn lệnh "nhỏ hơn" là slt. Các phép còn lại được ghép từ vài lệnh. So sánh bằng thì dùng xor: hai số giống nhau cho ra 0, rồi seqz đổi 0 thành 1. Lớn hơn thì đổi chỗ hai vế. Lớn hơn hoặc bằng là phủ định của nhỏ hơn, nên đảo kết quả bằng xori.
>
> Các lệnh này giống nhau ở cả ba version. Chỉ khác cách lấy hai vế.
>
> Về rẽ nhánh, điều kiện đúng thì bnez bước qua lệnh j để vào thân. Điều kiện sai thì j nhảy đi. Dùng thêm lệnh j vì bnez chỉ nhảy được một khoảng ngắn.
>
> WHILE khác IF ở chỗ cuối thân có lệnh nhảy ngược lên để kiểm tra lại. FOR cũng vậy, thêm bước cộng 1 vào biến đếm.
>
> Khi gặp IF, trình biên dịch phải sinh lệnh nhảy tới chỗ chưa đọc tới. Version 1 để trống rồi quay lại điền. Version 2 và 3 đặt trước một cái tên, tới nơi thì gắn tên đó vào.

### Giải thích

**Tự kiểm tra bằng số**
- `5 = 5`: `xor` cho 0, `seqz` đổi thành 1, tức là đúng.
- `5 >= 3`: `slt` hỏi "5 < 3?" cho 0, `xori` với 1 đảo thành 1, tức là đúng.

**Tên lệnh:** `slt` là "đặt 1 nếu nhỏ hơn", `seqz` là "đặt 1 nếu bằng 0", `snez` là "đặt 1 nếu khác 0", `bnez` là "nhảy nếu khác 0", `j` là "nhảy luôn".

**Vì sao cần cả `bnez` lẫn `j`?** `bnez` chỉ nhảy được khoảng 4 KB, `j` khoảng 1 MB. Thân vòng lặp dài vẫn nhảy tới được. Test `long_branch` kiểm tra đúng việc này.

**Tên nhãn trên slide** (`Ltiep`, `Lsai`, `Ldau`) đặt cho dễ đọc. Trong file `.s`, V1 dùng `kpl_L_<số lệnh>`, V2 và V3 dùng `kpl_L_<số nhãn>`.

**Mở mã ở đâu:** `compileIfSt`, `compileWhileSt` (`parser.c:479`, `:500`), `genFJ` (`codegen_riscv_version_2.c:90`).

---

## Slide 8. Vào và ra trên RARS

**Chỉ vào:** cột `a7` trong bảng, rồi ô tối bên phải.

### Lời nói

> Để đọc hay in, chương trình nhờ RARS bằng lệnh ecall. Thanh ghi a7 cho biết muốn làm gì.
>
> Phần in khá đơn giản: đưa dữ liệu vào a0, chọn dịch vụ, gọi ecall.
>
> Phần đọc cần giải thích thêm. RARS có dịch vụ đọc số nguyên, nhưng nó lấy cả dòng. Nếu người dùng nhập 5 và 3 trên cùng một dòng, lần đọc đầu lấy số 5 rồi bỏ luôn số 3. Máy ảo gốc thì đọc được cả hai.
>
> Vì vậy, bài tự đọc từng byte qua bộ đệm rồi ghép thành số. Khi đọc hết chữ số, ký tự kế tiếp được trả lại để lần đọc sau dùng.
>
> Riêng version 3 có thêm một việc: các thanh ghi a0, a1, a2, a7 cũng nằm trong nhóm giữ toán hạng, nên phải ghi cache ra bộ nhớ trước khi in.

### Giải thích

**Hiểu sâu hơn**
- `ecall` là lệnh nhờ hệ thống làm hộ. Ở đây "hệ thống" là RARS.
- **Bộ đệm** là vùng nhớ 128 byte. Chương trình xin một lần nhiều byte rồi lấy dần, hết thì xin tiếp.
- Ghép chữ số: đọc `1`, `2`, `3` thì tính 0×10+1 = 1, 1×10+2 = 12, 12×10+3 = 123.

**"Giống nhau ở cả ba version" nghĩa là gì?** Cùng dịch vụ và cùng cách đọc. Chi tiết có khác: V1 gọi hàm đọc byte bằng `ra`, V2 và V3 dùng `t6` để giữ địa chỉ quay về.

**Có thể bị hỏi:** *Nhập `5 A` thì sao?* `READI` lấy 5. Dấu cách được trả lại, nên `READC` tiếp theo đọc dấu cách, lần sau nữa mới đọc `A`.

---

## Slide 9. Ví dụ: khi ba thanh ghi không đủ

**Chỉ vào:** từng hàng của bảng cache, từ trên xuống. Chậm lại ở hàng "Đẩy 3, 4, 5".

### Lời nói

> Biểu thức này lồng sâu nên phải giữ sáu giá trị cùng lúc: địa chỉ của X và năm con số.
>
> Version 2 chỉ giữ được ba. Khi đẩy số 3, t3 đang chứa địa chỉ của X, nên địa chỉ này được cất ra bộ nhớ để nhường chỗ. Tương tự với số 4 và số 5. Tổng cộng ba lần cất.
>
> Sau đó tính ngược từ trong ra. 4 cộng 5 là 9, 3 cộng 9 là 12, đều có sẵn trong thanh ghi. Đến 2 cộng 12 thì phải nạp lại số 2. Rồi nạp lại số 1. Cuối cùng nạp lại địa chỉ của X để ghi 15.
>
> Version 3 có đủ thanh ghi cho cả sáu giá trị, nên không phải cất lần nào. Số lần đọc ghi bộ nhớ giảm từ 24 ở version 1, xuống 8, rồi còn 2.

### Giải thích

**Quy ước đọc bảng:** ô in đậm là giá trị vừa thay đổi. Ô trống là thanh ghi không còn được theo dõi, dù giá trị cũ có thể vẫn còn đó. `&X` là địa chỉ của X.

**Vì sao đẩy 3 lại vào `t3`?** Ba thanh ghi dùng xoay vòng: `t3`, `t4`, `t5`, rồi quay lại `t3`. Trước khi ghi đè, V2 cất giá trị cũ trong `t3` ra bộ nhớ.

**Vì sao V2 có 8 lần truy cập?** Cất 3, nạp lại 3, ghi 15 vào X, đọc X để in: 3 + 3 + 1 + 1 = 8. V3 chỉ còn hai việc cuối, nên là 2.

**Có thể bị hỏi:** *Người ta có viết biểu thức lồng như vậy không?* Hiếm. Nếu viết `1 + 2 + 3 + 4 + 5` không ngoặc thì tính dần từ trái, chỉ cần ba thanh ghi. Đó là lý do V3 lợi ít trên chương trình thường.

---

## Slide 10. Gọi hàm, tham biến VAR và mảng

**Chỉ vào:** cột "Bước của một lời gọi" từ 1 đến 5. Không cần đọc tên hàm trừ khi được hỏi.

### Lời nói

> Một lời gọi hàm đi qua năm bước. Nơi gọi chừa bốn ô đầu khung, rồi tính từng đối số. Mỗi đối số rơi đúng vào ô thứ 4, thứ 5 của khung mới. Đó cũng chính là chỗ hàm được gọi tìm tham số, nên không phải chép lại.
>
> Sau đó ghi dynamic link và static link, chuyển s0 sang khung mới, rồi nhảy. Khi xong, hàm để lại đúng một ô là kết quả. Thủ tục thì không để lại gì, và dùng genEP thay cho genEF.
>
> Ở version 2 và 3, toàn bộ cache phải được ghi ra bộ nhớ trước khi nhảy, vì hàm được gọi dùng lại các thanh ghi đó. Nhờ vậy đệ quy không làm hỏng dữ liệu.
>
> Với tham số VAR, nơi gọi truyền địa chỉ của biến. Thủ tục ghi vào địa chỉ đó, tức là ghi thẳng vào biến của nơi gọi.
>
> Với mảng, vị trí phần tử bằng ô đầu cộng chỉ số nhân kích thước. Mảng nhiều chiều thì lặp lại cho từng chiều. Lưu ý là mã sinh ra không kiểm tra chỉ số vượt mảng.

### Giải thích

**Hình dung bằng ví dụ `F(X)`**
1. Chừa bốn ô: kết quả, dynamic link, địa chỉ trở về, static link.
2. Tính `X`, giá trị rơi vào ô thứ 4.
3. Đưa đỉnh ngăn xếp về đầu khung mới. Đối số vẫn nằm yên trong bộ nhớ.
4. Ghi hai liên kết, đổi `s0`, nhảy vào `F`.
5. Trong `F`, tham số `N` cũng chính là ô thứ 4. Xong việc, `F` để lại ô kết quả.

**Hai việc nằm giữa bước 4 và 5, không có trên slide:** hàm được gọi cất `ra` vào khung, rồi dành chỗ cho biến cục bộ.

**Ví dụ mảng:** `A : ARRAY(. 10 .) OF INTEGER`, mỗi phần tử một ô. `A(.3.)` ở ô đầu + 3. Mảng hai chiều 10 × 10 thì `B(.2.)(.3.)` ở ô đầu + 2×10 + 3 = +23.

**Có thể bị hỏi:** *Thủ tục khác hàm ở đâu?* Thủ tục dùng `genProcedureCall` ở bước 4 và `genEP` ở bước 5, không để lại ô kết quả.

---

## Slide 11. Kiểm chứng và đo đạc trên RARS 1.6

**Chỉ vào:** thanh V1 và V2 trước để thấy mức giảm lớn, rồi mới so V2 với V3. Cuối cùng chỉ ô kết luận màu tối.

### Lời nói

> Mỗi version có bộ test riêng chạy trên RARS. Version 1 qua 15 trường hợp, version 2 qua 17, version 3 qua 28. Các test gồm chương trình mẫu, chia cho 0, tràn ngăn xếp, và với version 3 là những biểu thức nằm đúng ranh giới 24 thanh ghi.
>
> Biểu đồ là số lệnh đã chạy. Thanh của version 1 luôn dài bằng nhau để dễ so sánh, con số thật ghi bên cạnh.
>
> Từ version 1 sang version 2 giảm rất rõ, từ 23 đến 32 phần trăm. Từ version 2 sang version 3 chỉ giảm thêm từ 0,6 đến 3,5 phần trăm, dù số thanh ghi tăng gấp tám.
>
> Lý do là biểu thức thường gặp khá ngắn, ba thanh ghi gần như đã đủ. Thêm nữa, mỗi lần gọi hàm hay rẽ nhánh vẫn phải ghi hết cache ra bộ nhớ.
>
> Lưu ý đây là số lệnh trên bộ mô phỏng, không phải thời gian chạy, nên em không kết luận là nhanh hơn bao nhiêu.

### Giải thích

**Đọc số cho đúng**
- Phần trăm trong ngoặc luôn so với V1.
- "V2 sang V3 giảm 0,6–3,5%" là so V3 với V2. Ví dụ `example7`: 403 xuống 389 là giảm 3,5%.

**Số test khác nhau vì sao?** V2 chạy các test chung cộng thêm hai test riêng. V3 chạy hết phần của V2 cộng 11 test riêng, chủ yếu về ranh giới 24 thanh ghi và giới hạn ngăn xếp. Không nên so 28 với 15 như điểm số.

**Vì sao không nói "nhanh hơn 30%"?** RARS đếm số lệnh. Trên phần cứng thật, mỗi lệnh tốn thời gian khác nhau.

**Nếu demo trực tiếp** (chạy trong thư mục mã nguồn, thay `rars.jar` bằng đường dẫn thật):

```powershell
.\kplc_riscv.exe tests\example2.kpl ex2_v1.s
.\kplc_riscv_version_2.exe tests\example2.kpl ex2_v2.s
.\kplc_riscv_version_3.exe tests\example2.kpl ex2_v3.s
java -jar rars.jar nc me ic ex2_v1.s
java -jar rars.jar nc me ic ex2_v2.s
java -jar rars.jar nc me ic ex2_v3.s
```

Cờ `ic` in số lệnh đã chạy. Kết quả mong đợi: 3350, 2287, 2273.

---

## Slide 12. Bảo toàn ngữ nghĩa

**Chỉ vào:** ô đầu tiên bên trái, dành phần lớn thời gian ở đây. Ba ô còn lại nói một câu mỗi ô.

### Lời nói

> Dịch đúng nghĩa là chương trình mới phải cho kết quả như máy ảo gốc, kể cả ở những chỗ lạ.
>
> Ví dụ rõ nhất là example4. Hàm SUM tính tổng nhưng quên gán kết quả. Máy ảo gốc in ra 1. Số 1 này là kết quả của điều kiện WHILE ngay trước đó, còn sót lại ở đúng ô mà lời gọi sau dùng làm ô kết quả.
>
> Ở version 2 và 3, điều kiện nằm trong thanh ghi, nên nếu không cẩn thận thì ô nhớ sẽ không có số 1 đó. Vì vậy genFJ ghi điều kiện ra ô nhớ trước rồi mới bỏ đi.
>
> Ba điểm còn lại: giới hạn của FOR được tính lại mỗi vòng, hai vế của phép trừ và phép chia không được đảo, và lỗi khi chạy phải được báo rõ ràng.

### Giải thích

**`example4` từng bước**
1. Vòng `WHILE CH = 'y'` đúng, điều kiện là 1, nằm trên ngăn xếp.
2. Lệnh nhảy lấy điều kiện ra. Đỉnh ngăn xếp lùi lại, nhưng số 1 vẫn còn trong ô nhớ.
3. Các lời gọi trong thân vòng lặp dùng lại đúng ô đó làm ô kết quả.
4. `SUM` không gán kết quả, nên giá trị trả về là số 1 cũ.

Đây là lỗi của chương trình mẫu, không phải của trình biên dịch. Giữ đúng hành vi này để đối chiếu được với máy ảo.

**Vòng thanh ghi xoay một nấc:** với `8 - 3`, giả sử 3 ở `t3` còn 8 nằm trong bộ nhớ. Lấy 3 ra rồi nạp 8, nếu cũng nạp vào `t3` thì mất số 3. Xoay sang `t4` để giữ được cả hai.

**Mở mã ở đâu:** `genFJ` (`codegen_riscv_version_2.c:90`), `popOperand` (`:128`).

---

## Slide 13. Phân công AI và sinh viên

**Chỉ vào:** chỉ hai hàng bạn chọn, không đọc cả bảng.

### Lời nói

> [Điền theo thực tế. Nên chọn hai lỗi mà bạn giải thích được tường tận, không đọc cả bảng.]
>
> Gợi ý khung lời nói: AI hỗ trợ ở phần nào. Em đã kiểm tra bằng cách nào. Lỗi nào em phát hiện, nguyên nhân là gì, và em sửa ra sao.

### Giải thích

**Phần này bạn phải tự điền**, trên slide lẫn trong lời nói. Mỗi lỗi nên kể đủ bốn ý: hiện tượng, cách phát hiện, nguyên nhân, cách sửa.

**Nên chuẩn bị:** mở được đúng hàm liên quan tới lỗi đó, và chạy lại được test chứng minh đã sửa. Người hỏi thường yêu cầu giải thích một đoạn mã bất kỳ trong phần bạn nhận là mình làm.

---

## Slide 14. Kết luận và hướng mở rộng

**Chỉ vào:** cột trái nói nhanh, dừng lâu hơn ở cột phải.

### Lời nói

> Tóm lại, version 1 đưa bytecode đã chạy đúng sang RISC-V theo cách đơn giản nhất. Version 2 bỏ phần lớn các lần đi qua bộ nhớ không cần thiết. Version 3 đẩy ý tưởng đó tới giới hạn thanh ghi, và cho thấy thêm thanh ghi không còn giúp được nhiều.
>
> Muốn đi tiếp thì phải đổi cách làm: gộp các lần chỉnh và kiểm tra ngăn xếp, tính sẵn hằng số lúc biên dịch, và giữ biến trong thanh ghi.
>
> Em cảm ơn thầy cô và các bạn đã lắng nghe. Em sẵn sàng trả lời câu hỏi.

### Giải thích

**Giải thích các hướng mở rộng**
- **Gộp chỉnh `sp`:** hiện mỗi lần đẩy tốn vài lệnh để hạ `sp` và kiểm tra tràn. Có thể tính trước chỗ cần dùng rồi làm một lần ở đầu hàm.
- **Tính sẵn hằng số:** `2 + 3` luôn bằng 5, nên có thể sinh thẳng `li 5`.
- **Giữ biến trong thanh ghi:** biến đếm của vòng lặp được đọc ghi liên tục. Giữ nó trong thanh ghi sẽ bớt nhiều `lw`, `sw`, nhưng phải biết khi nào biến còn được dùng.

**Có thể bị hỏi:** *Nếu chỉ chọn một version thì chọn bản nào?* V2 cân bằng nhất: gần như đạt hết phần lợi của V3 mà quy ước thanh ghi đơn giản hơn. V1 hợp để học và gỡ lỗi, vì đối chiếu được từng lệnh với bytecode.
