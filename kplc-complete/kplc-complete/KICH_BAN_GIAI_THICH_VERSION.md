# Kịch bản giải thích các version của trình biên dịch KPL

Dành cho người mới. Phần A đi qua cơ chế: luồng biên dịch, khung ngăn xếp, quy ước thanh ghi, rồi cách một biểu thức KPL trở thành lệnh RISC-V. Phần này nói theo quy tắc chung và chỉ rõ hàm nào làm việc gì. Phần B mới đưa ví dụ cụ thể.

Đoạn trích dẫn (có vạch bên trái) là lời nói. Dòng **Trình chiếu** cho biết cần mở gì trên màn hình. Số sau dấu hai chấm, như `codegen_riscv.c:116`, là số dòng.

| Phần A: cơ chế | Phần B: minh họa |
|---|---|
| 1. Luồng biên dịch | 6. Chương trình mẫu và bytecode |
| 2. Ngữ nghĩa khung ngăn xếp | 7. Version 1 |
| 3. Quy ước thanh ghi | 8. Version 2 |
| 4. Từ biểu thức KPL đến lệnh RISC-V | 9. Version 3 |
| 5. Tổng hợp khác biệt | 10. Từng câu lệnh, và đọc ngược |
| | 11. Số liệu, 12. Hỏi đáp, Phụ lục |

# Phần A: cơ chế

## 1. Luồng biên dịch

> Trình biên dịch nhận file KPL và tạo file hợp ngữ RISC-V. Cả ba version dùng chung phần đầu: đọc chữ, hiểu cú pháp, tra tên, kiểm tra kiểu. Chúng khác nhau ở phần sau: khi đã hiểu một đoạn chương trình thì sinh mã ra sao.

### 1.1. Phần chung

| Chặng | Nhận vào | Cho ra | Hàm chính |
|---|---|---|---|
| Đọc ký tự | File `.kpl` | Từng ký tự | `readChar` trong `reader.c` |
| Từ vựng | Ký tự | Token | `getValidToken` trong `scanner.c` |
| Cú pháp | Token | Chuỗi lời gọi `compile...` | Các hàm `compile...` trong parser |
| Bảng ký hiệu | Khai báo | Vị trí của từng biến trong khung | `declareObject` trong `symtab.c` |
| Ngữ nghĩa | Tên và kiểu | Lỗi, hoặc cho đi tiếp | `checkDeclared...`, `checkTypeEquality` trong `semantics.c` |
| Sinh mã | Lời gọi `gen...` | Tùy version | Xem dưới đây |

> Điểm quan trọng: không có cây cú pháp nào được dựng lên. Parser đọc chương trình một lần, hiểu tới đâu thì gọi hàm `gen...` tới đó. Thứ tự gọi các hàm `gen...` chính là thứ tự các lệnh trong mã sinh ra.

### 1.2. Luồng của từng version

```text
V1   main_riscv.c
     initCodeBuffer
       → compile            parser.c gọi gen... trong codegen.c
                            mỗi gen... thêm một lệnh bytecode vào CodeBlock
       → writeRiscvCode     duyệt CodeBlock lần 1: kiểm tra đích nhảy, tìm đầu hàm
                            duyệt CodeBlock lần 2: emitInstruction in RISC-V
       → file .s

V2   main_riscv_version_2.c
     openTemporaryAssembly → beginRiscv
       → compile            parser_riscv_version_2.c gọi gen... trong
                            codegen_riscv_version_2.c, in RISC-V ngay
       → finishRiscv        in thông báo lỗi, đoạn hỗ trợ nhập
       → saveAssembly       chép file tạm ra file .s

V3   main_riscv_version_3.c
     cùng luồng với V2, dùng codegen_riscv_version_3.c
```

> V1 có hai giai đoạn: sinh bytecode cho cả chương trình, rồi mới dịch bytecode đó. V2 và V3 chỉ có một giai đoạn. Vì sinh mã ngay khi còn đang đọc, chúng ghi vào file tạm trước. Nếu chương trình có lỗi giữa chừng, file kết quả cũ không bị đụng tới.

### 1.3. Nhãn nhảy

> Khi gặp IF, trình biên dịch phải sinh lệnh nhảy tới chỗ nó chưa đọc tới. Hai cách giải quyết khác nhau.

| | V1 | V2, V3 |
|---|---|---|
| Cách làm | Sinh lệnh nhảy với đích trống, biết đích rồi quay lại điền | Đặt trước tên nhãn, tới nơi thì in nhãn đó ra |
| Hàm | `genJ`, `genFJ`, rồi `updateJ`, `updateFJ` (`codegen.c:228`, `:222`) | `genNewLabel`, `genJ`, `genFJ`, rồi `genPlaceLabel` |
| Địa chỉ hàm | Số thứ tự lệnh bytecode, `getCurrentCodeAddress` | Số nhãn, `genNewLabel` |

Đây cũng là khác biệt chính giữa `parser.c` và parser của V2. Parser của V3 chỉ khác V2 một dòng `#include`.

## 2. Ngữ nghĩa khung ngăn xếp

> Mỗi lần gọi hàm, chương trình cần một vùng nhớ riêng cho lần gọi đó: tham số, biến cục bộ, và thông tin để quay về. Vùng này gọi là khung. Các khung chồng lên nhau trên ngăn xếp: gọi hàm thì thêm khung, hàm kết thúc thì bỏ khung.

### 2.1. Các ô trong khung

Mỗi ô rộng 4 byte. Thứ tự ô giống nhau ở mọi version.

| Ô | Tên | Ý nghĩa | V1 | V2, V3 |
|---:|---|---|---:|---:|
| 0 | Kết quả | Giá trị hàm trả về | `0(s0)` | `-4(s0)` |
| 1 | Dynamic link (DL) | Khung của **nơi gọi**, để khôi phục khi quay về | `4(s0)` | `-8(s0)` |
| 2 | Return address (RA) | Lệnh cần chạy tiếp sau khi quay về | `8(s0)` | `-12(s0)` |
| 3 | Static link (SL) | Khung của **phạm vi bao ngoài theo khai báo**, để tìm biến bên ngoài | `12(s0)` | `-16(s0)` |
| 4 trở đi | Tham số, rồi biến cục bộ | | `16(s0)`... | `-20(s0)`... |
| sau đó | Toán hạng tạm | Giá trị đang tính dở | tới `s1` | tới `sp` |

Công thức cho ô thứ *k*: V1 là `s0 + 4k`, V2 và V3 là `s0 - 4k - 4`.

> Hai liên kết rất dễ nhầm. Dynamic link trả lời câu "ai gọi tôi". Static link trả lời câu "tôi được khai báo bên trong ai". Hai câu trả lời có thể khác nhau.

### 2.2. Vị trí biến được quyết định khi nào

> Vị trí của biến trong khung có ngay lúc biên dịch. Mỗi phạm vi có bộ đếm `frameSize`, bắt đầu từ 4 vì bốn ô đầu đã có việc. Mỗi khai báo lấy số hiện tại làm vị trí của mình, rồi tăng bộ đếm theo kích thước.

Việc này nằm trong `declareObject` (`symtab.c`), dùng chung cho mọi version. Tham số luôn chiếm một ô. Mảng chiếm đủ số ô của các phần tử.

### 2.3. Tìm biến của phạm vi bao ngoài

> Nếu biến thuộc hàm đang chạy thì dùng thẳng `s0`. Nếu thuộc phạm vi bên ngoài, ta đi theo static link, mỗi bước ra ngoài một cấp.

| | V1 | V2 | V3 |
|---|---|---|---|
| Đếm số cấp | `computeNestedLevel` (`codegen.c:22`), ghi vào bytecode | Ngay trong `emitScopeFrame` | Như V2 |
| Sinh lệnh đi theo SL | `emitScopeFrame` (`codegen_riscv.c:37`) | `emitScopeFrame` (`:168`) | `emitScopeFrame` (`:175`) |
| Cấp 0 | Chép `s0` sang `t0` | Dùng thẳng `s0`, không tốn lệnh | Như V2 |
| Cấp 1 | Một lệnh `lw` | Một lệnh `lw` | Một lệnh `lw` |
| Từ cấp 2 | Một vòng lặp nhỏ | Một vòng lặp nhỏ | Một vòng lặp nhỏ |
| Kết quả nằm ở | `t0` | `s0` hoặc `t0` | `s0` hoặc `ra` |

### 2.4. Vòng đời của một lần gọi

| Bước | Ai làm | Việc | Lời gọi trong parser | V1 | V2, V3 |
|---|---|---|---|---|---|
| 1 | Nơi gọi | Chừa 4 ô đầu khung | `genINT(4)` | `emitStackAdjustment` | `resizeStack` |
| 2 | Nơi gọi | Tính từng đối số, mỗi đối số rơi đúng vào ô 4, 5, ... | `compileArguments` | đẩy vào bộ nhớ | đẩy vào cache |
| 3 | Nơi gọi | Lùi đỉnh ngăn xếp về đầu khung mới | `genDCT(4 + số tham số)` | `emitStackAdjustment` | `resizeStack`, ghi cache ra bộ nhớ trước |
| 4 | Nơi gọi | Ghi DL, SL, đổi `s0`, nhảy | `genFunctionCall`, `genProcedureCall` | nhánh `OP_CALL` của `emitInstruction` | `genCall` |
| 5 | Hàm được gọi | Lưu `ra` vào ô 2 | đầu hàm | `writeRiscvCode`, tại lệnh được đánh dấu `called` | `genRoutineEntry` |
| 6 | Hàm được gọi | Dành chỗ cho cả khung | `genINT(frameSize)` | `emitStackAdjustment` | `resizeStack` |
| 7 | Hàm được gọi | Khôi phục và quay về | `genEF`, `genEP` | `emitReturn` | `genReturn` |

> Bước 2 và bước 6 khớp với nhau: nơi gọi đặt đối số vào đúng những ô mà hàm được gọi coi là tham số của mình. Vì vậy không cần chép lại.
>
> Lúc quay về, hàm để lại đúng một ô là ô kết quả. Thủ tục không để lại gì.

### 2.5. Khác biệt về ngăn xếp

| | V1 | V2, V3 |
|---|---|---|
| Vùng nhớ | Tự khai báo `kpl_stack` trong `.data` | Ngăn xếp có sẵn của RISC-V |
| Hướng lớn | Về địa chỉ cao | Về địa chỉ thấp |
| Đỉnh | `s1`, trỏ tới ô trống kế tiếp | `sp`, trỏ tới ô trên cùng |
| Sức chứa | 2048 ô | 2048 ô |
| Kiểm tra tràn | `emitStackCheck` | `checkStack` |

## 3. Quy ước thanh ghi

> Thanh ghi là các ô chứa nằm ngay trong bộ xử lý. RISC-V có 32 thanh ghi. Mỗi version tự chia việc cho chúng, và đây là chỗ ba version khác nhau rõ nhất.

| Vai trò | V1 | V2 | V3 |
|---|---|---|---|
| Khung hiện tại | `s0` | `s0` | `s0` |
| Đỉnh ngăn xếp | `s1` | `sp` | `sp` |
| Mốc đầu ngăn xếp | `s2` | `s2` | `s2` |
| Giới hạn ngăn xếp | `s3` | `s3` | `s3` |
| Giữ toán hạng qua nhiều lệnh | không có | `t3`, `t4`, `t5` | 24 thanh ghi |
| Chỗ nháp trong một thao tác | `t0`, `t1` | `t0`, `t1` | `ra` |
| Địa chỉ quay về | `ra` | `ra` | `ra`, cất vào khung ở đầu hàm |
| Gọi hệ thống | `a0`, `a1`, `a2`, `a7` | như V1 | như V1, nhưng chúng cũng thuộc nhóm 24 |

24 thanh ghi của V3: `t0`–`t6`, `a0`–`a7`, `s1`, `s4`–`s11`. Tám thanh ghi còn lại là `zero`, `ra`, `sp`, `gp`, `tp`, `s0`, `s2`, `s3`.

### 3.1. Ngăn xếp toán hạng và cache

> Toán hạng là giá trị đang chờ được tính. V1 để mọi toán hạng trong bộ nhớ. V2 và V3 giữ những toán hạng trên cùng trong thanh ghi. Nhóm thanh ghi đó gọi là cache.
>
> Các thanh ghi trong cache được dùng xoay vòng. Trình biên dịch chỉ cần nhớ hai số: `oldestOperandRegister`, giá trị sâu nhất đang ở thanh ghi nào; và `cachedOperands`, đang giữ bao nhiêu giá trị. Hai số này chỉ tồn tại lúc biên dịch, không có trong chương trình chạy.

| Thao tác nền | V1 | V2 | V3 | Việc |
|---|---|---:|---:|---|
| Đẩy | `emitPush` (`:30`) | `pushOperand` `:109` | `:119` | Dành ô và trả về thanh ghi chứa giá trị mới. Cache đầy thì cất giá trị sâu nhất ra bộ nhớ (spill) |
| Lấy ra | `lw` viết trong từng nhánh | `popOperand` `:128` | `:138` | Trả về thanh ghi chứa đỉnh và bỏ nó đi. Cache rỗng thì nạp từ bộ nhớ |
| Xem đỉnh để sửa tại chỗ | `lw` rồi `sw` | `peekOperand` `:122` | `:132` | Như lấy ra, nhưng không bỏ |
| Ghi hết ra bộ nhớ | không cần | `flushOperands` `:43` | `:52` | Đưa mọi giá trị trong cache về đúng ô |

### 3.2. Khi nào cache phải ghi ra bộ nhớ

| Lúc | Lý do |
|---|---|
| Cache đầy | Lấy chỗ cho giá trị mới, chỉ cất một giá trị |
| Trước lời gọi hàm, kể cả `READI`, `READC` | Đoạn mã được gọi dùng lại chính các thanh ghi đó |
| Tại nhãn và lệnh nhảy | Đi đường nào tới cũng phải thấy dữ liệu ở cùng một nơi |
| Khi đổi đỉnh ngăn xếp nhiều ô (`genINT`, `genDCT`) | Giữ cho ô nhớ và cache khớp nhau |
| Trước khi in, chỉ ở V3 | Lệnh in cần `a0`, `a1`, `a2`, `a7`, mà chúng có thể đang giữ toán hạng |

### 3.3. Vì sao V3 dùng được `ra` làm chỗ nháp

> Mỗi hàm cất `ra` vào khung ngay lệnh đầu tiên và nạp lại ngay trước khi quay về. Ở giữa, `ra` không giữ gì cần thiết. V3 lấy nó làm chỗ nháp để `t0` và `t1` được vào nhóm 24.

## 4. Từ biểu thức KPL đến lệnh RISC-V

### 4.1. Nguyên tắc

> Mọi biểu thức tuân theo một quy tắc duy nhất: **sinh mã cho một biểu thức thì sau khi chạy, đỉnh ngăn xếp có thêm đúng một giá trị, là kết quả của nó.**
>
> Từ đó suy ra cách làm phép toán hai ngôi: sinh mã cho vế trái, sinh mã cho vế phải, rồi sinh lệnh tính. Lệnh tính lấy hai giá trị trên cùng và để lại một. Biểu thức dài tới đâu cũng chỉ là lặp lại quy tắc này.

### 4.2. Parser quyết định thứ tự

Phần này giống nhau ở cả ba version. Số dòng cũng trùng nhau giữa `parser.c` và hai parser riêng.

```text
compileCondition :620        biểu thức, dấu so sánh, biểu thức → genEQ, genLT, ...
  compileExpression :680     dấu + hoặc - ở đầu                → genNEG
    compileExpression2 :701
      compileTerm :760
        compileFactor :819   số, biến, lời gọi hàm, ngoặc      → genLC, gen...Value, ...
        compileTerm2 :768    * và /                            → genML, genDV
      compileExpression3 :711   + và -                         → genAD, genSB
```

> Nhân chia nằm sâu hơn cộng trừ, nên được sinh mã trước. Độ ưu tiên của phép toán đến từ cấu trúc này, không cần bảng ưu tiên nào.
>
> Với các phép cùng cấp, lệnh tính được sinh ngay sau khi đọc xong vế phải, rồi mới đọc tiếp. Vì vậy phép trừ và phép chia được tính từ trái sang phải.

Lưu ý: dấu trừ ở đầu được áp dụng sau khi cả dãy cộng trừ phía sau đã tính xong. Nói cách khác, `- a + b` được hiểu là `-(a + b)`, khác với toán học thông thường. Cả ba version đều như vậy vì chung quy tắc này.

### 4.3. Từ thành phần biểu thức đến lệnh

Cột "Lời gọi" giống nhau ở mọi version. V1 biến nó thành opcode rồi `emitInstruction` (`codegen_riscv.c:116`) mới in RISC-V. V2 và V3 in ngay trong hàm đó.

| Thành phần | Lời gọi | V1: opcode, hàm in | V2 | V3 | Lệnh RISC-V cốt lõi |
|---|---|---|---:|---:|---|
| Hằng số | `genLC` | `LC`, `emitInstruction` | `:241` | `:245` | `li` |
| Giá trị biến, tham số | `genVariableValue`, `genParameterValue` | `LV`, `emitFrameAccess` | `genFrameValue` `:209` | `:213` | `lw` từ khung |
| Địa chỉ biến | `genVariableAddress` | `LA`, `emitFrameAccess` | `genFrameAddress` `:194` | `:201` | `sub`, `srli`, có thể thêm `addi` |
| Đọc qua địa chỉ (tham số `VAR`, phần tử mảng) | `genLI` | `LI`, `emitInstruction` | `:252` | `:256` | `slli`, `add`/`sub`, `lw` |
| `+`, `-`, `*` | `genAD`, `genSB`, `genML` | `AD`, `SB`, `ML`, `emitBinary` | `genBinary` `:274` | `:278` | `add`, `sub`, `mul` |
| `/` | `genDV` | `DV`, `emitBinary` | `:305` | `:309` | kiểm tra số chia, rồi `div` |
| Dấu trừ ở đầu | `genNEG` | `NEG`, `emitInstruction` | `:269` | `:273` | `neg` |
| `=`, `!=` | `genEQ`, `genNE` | `EQ`, `NE`, `emitBinary` | `genEquality` `:289` | `:293` | `xor`, rồi `seqz` hoặc `snez` |
| `<`, `>` | `genLT`, `genGT` | `LT`, `GT`, `emitBinary` | `genBinary` | `genBinary` | `slt`; `>` thì đổi chỗ hai vế |
| `>=`, `<=` | `genGE`, `genLE` | `GE`, `LE`, `emitBinary` | `genNotLess` `:297` | `:301` | `slt`, rồi `xori` với 1 để đảo kết quả |
| Lời gọi hàm | `genFunctionCall` | `CALL`, `emitInstruction` | `genCall` `:320` | `:324` | `sw` hai liên kết, `mv`, `jal` |
| Ghi vào biến | `genST` | `ST`, `emitInstruction` | `:257` | `:261` | `slli`, `add`/`sub`, `sw` |

Phần tử mảng do `compileIndexes` (`parser.c:898`) xử lý. Với mỗi chỉ số, hàm này gọi `genLC`, `genML`, `genAD` để cộng "chỉ số nhân kích thước phần tử" vào địa chỉ.

### 4.4. Địa chỉ được biểu diễn thế nào

> Địa chỉ nằm trên ngăn xếp không phải địa chỉ byte mà là số thứ tự ô, tính từ mốc `s2`. Nhờ vậy parser chỉ cần cộng số ô khi tính vị trí phần tử mảng, không phải biết mỗi ô rộng bao nhiêu byte hay ngăn xếp lớn về phía nào. Đến lúc đọc hoặc ghi thật mới đổi sang byte.

Với số thứ tự ô *i*: V1 đổi thành `s2 + 4i`, V2 và V3 đổi thành `s2 - 4i - 4` (hàm `emitIndirect`).

### 4.5. Cùng một phép toán hai ngôi, ba cách sinh

| Bước | V1: `emitBinary` | V2: `genBinary` | V3: `genBinary` |
|---|---|---|---|
| Lấy vế phải | Luôn `lw` vào `t1` | `popOperand`: có sẵn trong cache, nếu không thì `lw` vào `t1` | Như V2, nhưng nạp vào `ra` |
| Lấy vế trái | Luôn `lw` vào `t0` | `peekOperand`: có sẵn trong cache, nếu không thì `lw` vào một thanh ghi cache | Như V2 |
| Tính | Một lệnh | Một lệnh | Một lệnh |
| Trả kết quả | Luôn `sw` | Để lại trong thanh ghi của vế trái | Như V2 |

> V1 sinh cùng một khuôn dù trước đó có gì. V2 và V3 nhìn vào trạng thái cache rồi mới quyết định, nên cùng một phép cộng có thể sinh ra số lệnh khác nhau tùy chỗ.

## 5. Tổng hợp khác biệt

| | V1 | V2 | V3 |
|---|---|---|---|
| Phương hướng | Dùng lại bytecode đã chạy đúng | Bỏ tầng giữa, giảm đọc ghi bộ nhớ | Giữ cách của V2, dùng hết thanh ghi còn trống |
| Số giai đoạn | Hai: bytecode, rồi RISC-V | Một | Một |
| Parser | `parser.c` | `parser_riscv_version_2.c` | Như V2, khác một dòng `#include` |
| Bộ sinh mã | `codegen.c` và `codegen_riscv.c` | `codegen_riscv_version_2.c` | `codegen_riscv_version_3.c` |
| Đích nhảy | Điền lại sau | Nhãn | Nhãn |
| Toán hạng | Bộ nhớ | Tối đa 3 trong thanh ghi | Tối đa 24 trong thanh ghi |
| Chỗ nháp | `t0`, `t1` | `t0`, `t1` | `ra` |
| Ngăn xếp | Vùng riêng, lớn lên | `sp`, lớn xuống | `sp`, lớn xuống |

> Tóm lại, từ V1 sang V2 là đổi cách làm. Từ V2 sang V3 là giữ cách làm, đổi số lượng thanh ghi và chỗ nháp.

# Phần B: minh họa

## 6. Chương trình mẫu và bytecode

**Trình chiếu:** chương trình `cong.kpl`.

```pascal
PROGRAM CONG;
VAR X : INTEGER;
BEGIN
  X := 2 + 3;
  CALL WRITEI(X)
END.
```

> Đây là một chương trình viết bằng KPL, một ngôn ngữ nhỏ giống Pascal. Nó tính 2 cộng 3, cất vào X, rồi in ra 5.
>
> Bộ xử lý không hiểu dòng `X := 2 + 3`. Nó chỉ hiểu những lệnh rất nhỏ, kiểu "cộng hai số này" hay "ghi số này vào ô nhớ kia". Trình biên dịch là chương trình chuyển từ cách viết của người sang những lệnh nhỏ đó.
>
> Cách tính theo ngăn xếp: đẩy 2, đẩy 3, lấy cả hai ra, cộng lại, rồi đẩy 5.

### Bản gốc: sinh mã cho máy ảo

**Trình chiếu:** kết quả của `./kplc cong.kpl cong.bin -dump`.

```text
2:  LA 0,4     đẩy địa chỉ của X
3:  LC 2       đẩy số 2
4:  LC 3       đẩy số 3
5:  AD         lấy hai số trên cùng, cộng, đẩy kết quả
6:  ST         ghi kết quả vào địa chỉ của X
```

> Bản gốc chưa sinh lệnh cho bộ xử lý thật. Nó sinh lệnh cho một máy ảo, tức là một chương trình đóng vai bộ xử lý. Những lệnh này gọi là bytecode.
>
> Trình biên dịch đọc mã nguồn từ trái sang phải đúng một lần. Gặp X thì sinh `LA`. Gặp số 2 thì sinh `LC 2`. Đọc xong vế phải thì sinh `AD`, hết câu gán thì sinh `ST`. Đọc tới đâu sinh mã tới đó.

**Phương hướng:** chọn một máy đích thật đơn giản để tập trung làm đúng phần phân tích ngôn ngữ.

> Cái được là dễ làm và dễ kiểm tra. Cái mất là phải có máy ảo `kplrun` đứng giữa thì mới chạy được. Ba version sau bỏ máy ảo này và sinh lệnh cho bộ xử lý RISC-V. Ở đây chúng ta chạy các lệnh đó trên bộ mô phỏng RARS.

**File chính:** `parser.c`, `codegen.c`, `interpreter/VM_duongnn.c`.

## 7. Version 1: dịch từng lệnh bytecode

**Trình chiếu:** sơ đồ, rồi hàm `emitInstruction` trong `codegen_riscv.c`.

```text
.kpl → parser.c → bytecode → codegen_riscv.c → .s (RISC-V)
```

> Ta đã có bytecode chạy đúng. Vậy cách nhanh nhất để có mã RISC-V là gì? Lấy từng lệnh bytecode, thay bằng một nhóm lệnh RISC-V làm đúng việc đó.
>
> Hãy hình dung việc dịch một văn bản bằng cách tra từ điển từng từ. Nghĩa thì đúng, nhưng câu văn dài dòng.

**Trình chiếu:** mã V1 sinh cho lệnh `AD`.

```asm
    lw t0, -8(s1)      # nạp số 2 từ bộ nhớ
    lw t1, -4(s1)      # nạp số 3 từ bộ nhớ
    addi s1, s1, -4    # hạ đỉnh ngăn xếp
    add t0, t0, t1     # cộng
    sw t0, -4(s1)      # ghi số 5 ra bộ nhớ
```

> Trong năm lệnh này, chỉ một lệnh thật sự cộng. Các lệnh còn lại lo chuyển dữ liệu và giữ ngăn xếp cho đúng.
>
> Phí nhất là số 3. Lệnh ngay trước vừa có số 3 trong thanh ghi, đem ghi ra bộ nhớ, rồi lệnh này lại nạp nó trở vào. V1 làm vậy vì nó dịch mỗi lệnh một cách độc lập, không nhớ lệnh trước để lại gì.

**Phương hướng:** giữ nguyên phần phân tích và bytecode, chỉ thêm một tầng dịch ở cuối.

**Các bước thực hiện**

1. Chạy `parser.c` như cũ để có danh sách bytecode.
2. Duyệt trước một lượt: kiểm tra đích nhảy hợp lệ, đánh dấu nơi bắt đầu của mỗi hàm, xem chương trình có cần nhập xuất không.
3. Duyệt lượt hai: mỗi lệnh bytecode số *n* được đặt nhãn `kpl_L_n`, rồi `emitInstruction` in nhóm lệnh RISC-V tương ứng.
4. Thêm các đoạn hỗ trợ: đọc số, báo lỗi chia cho 0, báo tràn ngăn xếp.

| Điểm mạnh | Điểm yếu |
|---|---|
| Dễ hiểu, đối chiếu được từng lệnh với bytecode | Toán hạng nào cũng đi qua bộ nhớ |
| Dùng lại toàn bộ phần đã chạy đúng | Mã dài, nhiều lệnh thừa |

## 8. Version 2: giữ 3 giá trị trên cùng trong thanh ghi

**Trình chiếu:** sơ đồ, rồi `pushOperand` và `popOperand` trong `codegen_riscv_version_2.c`.

```text
.kpl → parser_riscv_version_2.c → codegen_riscv_version_2.c → .s
```

> V2 sửa đúng chỗ phí vừa rồi, bằng hai thay đổi.
>
> Thay đổi một: bỏ bước bytecode. Trình phân tích gọi thẳng hàm sinh lệnh RISC-V.
>
> Thay đổi hai, cũng là phần quan trọng nhất: giữ tối đa ba giá trị trên cùng của ngăn xếp trong ba thanh ghi `t3`, `t4`, `t5`. Nếu ngăn xếp là chồng đĩa để trong tủ, thì V2 cầm ba chiếc trên cùng trên tay. Cần dùng thì có ngay, khỏi mở tủ.

**Trình chiếu:** mã V2 cho phần `2 + 3`, đã lược các lệnh chỉnh và kiểm tra `sp`.

```asm
    li t4, 2           # số 2 nằm trong t4
    li t5, 3           # số 3 nằm trong t5
    add t4, t4, t5     # cộng luôn, không đụng bộ nhớ
```

> Còn `t3` đang giữ địa chỉ của X, chờ đến lúc gán.
>
> Vậy cần giữ giá trị thứ tư thì sao? Tay đã đầy, nên V2 cất giá trị nằm sâu nhất ra bộ nhớ để lấy chỗ. Việc này gọi là spill. Chọn giá trị sâu nhất vì theo luật ngăn xếp, nó được dùng muộn nhất.
>
> Ba thanh ghi được dùng xoay vòng: hết `t5` thì quay về `t3`. Nhờ vậy khi cất giá trị sâu nhất, không phải dời các giá trị còn lại.

**Trình chiếu:** bảng theo dõi `X := 1 + (2 + (3 + (4 + 5)))`.

| Bước | t3 | t4 | t5 | Bộ nhớ |
|---|---|---|---|---|
| Đẩy địa chỉ X, 1, 2 | địa chỉ X | 1 | 2 | |
| Đẩy 3 | **3** | 1 | 2 | cất địa chỉ X |
| Đẩy 4 | 3 | **4** | 2 | cất thêm 1 |
| Đẩy 5 | 3 | 4 | **5** | cất thêm 2 |
| Cộng 4 + 5 | 3 | **9** | | |
| Cộng 3 + 9 | **12** | | | |
| Nạp lại 2, cộng 12 | | **14** | | lấy 2 về |
| Nạp lại 1, cộng 14 | | | **15** | lấy 1 về |
| Gán vào X | | | 15 | lấy địa chỉ X về, ghi 15 |

> Có một quy tắc an toàn. Trước khi gọi hàm, hoặc tại chỗ rẽ nhánh và vòng lặp, V2 ghi hết giá trị đang cầm ra bộ nhớ. Hàm được gọi cũng dùng `t3` đến `t5`, nên không ghi ra thì mất dữ liệu. Còn ở chỗ hai nhánh gặp nhau, phải bảo đảm dù đi đường nào thì dữ liệu cũng nằm cùng một nơi.

**Phương hướng:** bỏ tầng trung gian, giảm số lần đọc ghi bộ nhớ, vẫn giữ cách tính theo ngăn xếp cho dễ đúng.

**Các bước thực hiện**

1. Sửa `parser.c` thành `parser_riscv_version_2.c`. Chỗ rẽ nhánh dùng nhãn thay cho cách điền địa chỉ sau.
2. Viết lại các hàm `gen...` để in thẳng RISC-V.
3. Xây các thao tác nền: `pushOperand` (đẩy), `popOperand` (lấy ra), `peekOperand` (xem đỉnh), `flushOperands` (ghi hết ra bộ nhớ). Mọi phép toán đều dựa trên các hàm này.
4. Ghi mã vào file tạm trước. Chỉ khi biên dịch xong mới chép ra file kết quả, vì V2 sinh mã ngay trong lúc còn đang đọc chương trình và có thể gặp lỗi giữa chừng.

| Điểm mạnh | Điểm yếu |
|---|---|
| Biểu thức ngắn được tính trong thanh ghi | Biểu thức lồng sâu vẫn phải cất ra bộ nhớ |
| Ít hơn V1 khoảng 23–32% số lệnh chạy | Mất bytecode để đối chiếu, khó gỡ lỗi hơn |

## 9. Version 3: tăng lên 24 thanh ghi

**Trình chiếu:** mảng `operandRegisters` trong `codegen_riscv_version_3.c`.

> V2 chỉ cầm được ba giá trị. Câu hỏi tự nhiên là: RISC-V có tới 32 thanh ghi, sao không dùng nhiều hơn?
>
> V3 làm đúng việc đó. Cách làm giống hệt V2, chỉ tăng từ 3 lên 24.
>
> Vì sao là 24 mà không phải 32? Vì tám thanh ghi đã có việc riêng.

| Thanh ghi để riêng | Lý do |
|---|---|
| `zero` | Luôn bằng 0 |
| `sp`, `s0`, `s2`, `s3` | Đỉnh ngăn xếp, khung hàm hiện tại, mốc đầu và giới hạn ngăn xếp |
| `gp`, `tp` | Theo quy ước dành cho hệ thống |
| `ra` | Làm chỗ nháp |

> Đáng chú ý là `ra`. Bình thường nó giữ địa chỉ để hàm quay về. V3 dám dùng nó làm nháp vì mỗi hàm KPL đều cất `ra` vào bộ nhớ ngay khi bắt đầu, và nạp lại trước khi trở về.
>
> Phải làm vậy vì V2 dùng `t0` và `t1` làm nháp, còn ở V3 hai thanh ghi này đã được đưa vào nhóm 24.

**Trình chiếu:** kết quả của cùng biểu thức `X := 1 + (2 + (3 + (4 + 5)))`.

| | V1 | V2 | V3 |
|---|---:|---:|---:|
| Số lệnh chạy | 79 | 56 | 50 |
| Số lần đọc/ghi bộ nhớ (`lw`, `sw`) | 24 | 8 | 2 |

> V2 phải cất ba lần và lấy lại ba lần. V3 không cần lần nào. Hai lần còn lại là ghi vào X và đọc X để in ra, đều cần thiết.

**Phương hướng:** giữ nguyên thuật toán của V2, chỉ mở rộng tài nguyên.

**Các bước thực hiện**

1. Đổi `OPERAND_REGISTERS` từ 3 thành 24 và liệt kê 24 thanh ghi.
2. Rà mọi chỗ dùng `t0`, `t1` làm nháp, chuyển sang `ra` hoặc một thanh ghi chắc chắn đang trống.
3. Xử lý riêng phần in. Lệnh hệ thống `ecall` cần `a0`, `a1`, `a2`, `a7`, mà giờ chúng có thể đang giữ dữ liệu, nên phải ghi dữ liệu ra bộ nhớ trước.
4. Thêm test ở đúng ranh giới: biểu thức cần 24 thanh ghi thì không được spill, cần 29 thì phải spill và vẫn ra kết quả đúng.

| Điểm mạnh | Điểm yếu |
|---|---|
| Biểu thức sâu tới 24 giá trị không cần spill | Biểu thức thường ngày hiếm khi cần quá 3 giá trị |
| Phần phân tích không đổi so với V2 | Phải cẩn thận hơn khi gọi hệ thống |

## 10. Từ KPL sang RISC-V, và đọc ngược lại

Phần này đi theo cả hai chiều: câu lệnh KPL được dịch ra gì, và nhìn hợp ngữ thì đoán lại câu KPL thế nào. Các đoạn mã lấy từ đầu ra của V2, đã lược các lệnh chỉnh và kiểm tra `sp`, cùng lệnh `sw` cất điều kiện ra ngăn xếp ngay trước `bnez`. V3 sinh cùng cấu trúc, chỉ khác tên một số thanh ghi. V1 cũng cùng ý tưởng nhưng dùng `s1` làm đỉnh ngăn xếp và ngăn xếp lớn dần lên.

> Trong repo, trình biên dịch chỉ đi một chiều: từ KPL sang RISC-V. Không có công cụ dịch ngược. Nhưng vì mỗi câu KPL luôn sinh ra cùng một khuôn lệnh, ta có thể nhìn khuôn đó để nhận ra câu gốc. Biết cách này thì đọc file `.s` và gỡ lỗi dễ hơn nhiều.

### 10.1. Quy trình dịch một câu lệnh

Lấy `X := X - 1` làm ví dụ.

| Bước | Việc làm | Ở đâu |
|---|---|---|
| 1 | Cắt chữ thành token: `X`, `:=`, `X`, `-`, `1` | `scanner.c` |
| 2 | Nhận ra đây là câu gán | `compileStatement`, `compileAssignSt` |
| 3 | Tra `X`: đã khai báo chưa, nằm ở ô nào trong khung | `symtab.c`, `semantics.c` |
| 4 | Sinh lệnh lấy địa chỉ `X` | `genVariableAddress` |
| 5 | Sinh lệnh cho vế phải: nạp `X`, nạp `1`, trừ | `genVariableValue`, `genLC`, `genSB` |
| 6 | Kiểm tra hai vế cùng kiểu, rồi sinh lệnh ghi | `checkTypeEquality`, `genST` |

> Điều cần nhớ: các bước này xen kẽ nhau. Trình biên dịch không đọc hết câu rồi mới sinh mã, mà hiểu tới đâu sinh tới đó.

### 10.2. Gán: `X := X - 1`

```asm
    sub t4, s2, s0       # tính địa chỉ của X, dưới dạng số thứ tự ô
    srli t4, t4, 2
    addi t4, t4, 4       # X là ô số 4 trong khung
    lw t5, -20(s0)       # nạp giá trị X
    li t3, 1
    sub t5, t5, t3       # X - 1
    slli t0, t4, 2       # đổi số thứ tự ô thành địa chỉ byte
    sub t0, s2, t0
    sw t5, -4(t0)        # ghi vào X
```

**Dấu hiệu đọc ngược:** bộ ba `slli`, `sub ..., s2, ...`, `sw` là phép gán. Số trong `addi` cho biết gán vào ô nào.

### 10.3. Rẽ nhánh: `IF N = 0 THEN ... ELSE ...`

```asm
    lw t3, -20(s0)       # N
    li t4, 0
    xor t3, t3, t4       # hai số bằng nhau thì xor ra 0
    seqz t3, t3          # đổi thành 1 nếu đúng, 0 nếu sai
    bnez t3, kpl_L_6     # đúng: đi tiếp vào THEN
    j kpl_L_3            # sai: nhảy tới ELSE
kpl_L_6:
    ...                  # THEN
    j kpl_L_9            # bỏ qua ELSE
kpl_L_3:
    ...                  # ELSE
kpl_L_9:
```

> Lúc sinh lệnh nhảy tới ELSE, trình biên dịch chưa biết ELSE nằm ở đâu, vì chưa đọc tới. V2 đặt trước một cái tên, `kpl_L_3`, và sẽ gắn tên đó vào đúng chỗ sau. V1 thì để trống địa chỉ trong bytecode rồi quay lại điền, gọi là backpatching.

**Dấu hiệu đọc ngược:** `bnez` nhảy qua một lệnh `j` là điểm kiểm tra điều kiện. Nếu cuối nhánh THEN có `j` đi xuống phía dưới thì có ELSE.

### 10.4. Lặp: `WHILE X > 0 DO X := X - 1`

```asm
kpl_L_23:
    lw t4, -20(s0)
    li t5, 0
    slt t4, t5, t4       # 0 < X, tức là X > 0
    bnez t4, kpl_L_27
    j kpl_L_24           # sai: thoát
kpl_L_27:
    ...                  # thân vòng lặp
    j kpl_L_23           # quay lại kiểm tra
kpl_L_24:
```

**Dấu hiệu đọc ngược:** giống IF, nhưng cuối thân có `j` **quay lên** phía trên.

`FOR` cũng có lệnh nhảy lên như vậy, kèm thêm ba dấu hiệu: gán giá trị đầu trước vòng lặp, so sánh `<=` (`slt` rồi `xori ..., 1`), và cộng 1 vào biến đếm ngay trước khi nhảy lên.

### 10.5. Mảng: `A(.X.) := X`

```asm
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 5       # ô đầu của mảng A
    lw t4, -20(s0)       # chỉ số X
    li t5, 1             # mỗi phần tử chiếm 1 ô
    mul t4, t4, t5
    add t3, t3, t4       # ô của A(.X.)
```

> Công thức là: ô đầu mảng, cộng chỉ số nhân kích thước phần tử. Mảng nhiều chiều thì lặp lại phép nhân và cộng này cho từng chiều.

**Dấu hiệu đọc ngược:** `mul` với một hằng số rồi `add` vào một **địa chỉ** là truy cập mảng. Lưu ý: mã sinh ra không kiểm tra chỉ số có vượt mảng hay không.

### 10.6. Gọi hàm: `F(X)`

```asm
    addi sp, sp, -16     # chừa 4 ô đầu khung
    lw t3, -20(s0)       # tính đối số X (đã dành ô cho nó)
    sw t3, 0(sp)         # đặt đối số vào khung mới
    addi sp, sp, 20      # đưa sp về mốc của khung mới
    sw s0, -8(sp)        # nhớ khung của nơi gọi
    sw s0, -16(sp)       # nhớ khung của phạm vi bao ngoài
    mv s0, sp            # chuyển sang khung mới
    jal kpl_L_1          # nhảy vào F
```

Trong `F`, lệnh đầu tiên là `sw ra, -12(s0)`. Lúc kết thúc:

```asm
    lw ra, -12(s0)
    addi sp, s0, -4      # hàm: để lại 1 ô kết quả
    lw s0, -8(s0)
    ret
```

Thủ tục dùng `mv sp, s0` thay cho dòng `addi`, vì không có kết quả để lại.

> Với tham số `VAR`, nơi gọi đặt vào khung **địa chỉ** của biến thay vì giá trị. Trong thủ tục, muốn đọc biến đó phải đi hai bước: nạp địa chỉ, rồi nạp giá trị tại địa chỉ ấy.

**Dấu hiệu đọc ngược**

- `sw ra, -12(s0)` ngay sau một nhãn: bắt đầu một hàm hoặc thủ tục.
- `addi sp, s0, -4` trước `ret` là `FUNCTION`; `mv sp, s0` là `PROCEDURE`.
- `jal kpl_L_...`: lời gọi. Số ô đối số bằng số trong `addi sp, sp, 20` chia 4, trừ 4. Ở đây là 20/4 − 4 = 1.

### 10.7. Bảng tra nhanh khi đọc ngược

| Thấy trong hợp ngữ | Câu KPL tương ứng |
|---|---|
| `li t4, 3` | Hằng số `3` |
| `add`, `sub`, `mul`, `div` trên toán hạng | `+`, `-`, `*`, `/` |
| `xor` + `seqz` / `xor` + `snez` | `=` / `!=` |
| `slt` | `<` hoặc `>`, tùy thứ tự toán hạng |
| `slt` + `xori ..., 1` | `>=` hoặc `<=`, tùy thứ tự toán hạng |
| `bnez` + `j` xuống dưới | `IF` |
| `bnez` + `j`, cuối thân có `j` lên trên | `WHILE` hoặc `FOR` |
| `lw t0, -16(s0)` rồi đọc theo `t0` | Dùng biến của phạm vi bao ngoài |
| `li a7, 1` + `ecall` | `CALL WRITEI(...)` |
| `li a7, 64` + `ecall` | `CALL WRITEC(...)` |
| `li a7, 11` + `ecall` | `CALL WRITELN` |
| `li a7, 93` + `ecall` | Kết thúc chương trình |

### 10.8. Thử đọc ngược một đoạn

**Trình chiếu:** cho người nghe đoán trước khi mở đáp án.

```asm
    sub t3, s2, s0
    srli t3, t3, 2
    addi t3, t3, 4
    li t4, 2
    li t5, 3
    add t4, t4, t5
    slli t0, t3, 2
    sub t0, s2, t0
    sw t4, -4(t0)
```

> Ba dòng đầu lấy địa chỉ ô số 4, tức biến đầu tiên. Ba dòng giữa tính 2 cộng 3. Ba dòng cuối ghi kết quả vào ô đó. Vậy câu gốc là: *biến thứ nhất* `:= 2 + 3`.

> Ta không biết biến đó tên X. Tên đã mất khi dịch.

| Khôi phục được | Đã mất |
|---|---|
| Phép tính, điều kiện, vòng lặp | Tên biến, tên hàm, chú thích |
| Hàm hay thủ tục, số ô đối số | Tên hằng `CONST` và tên kiểu `TYPE` |
| Vị trí biến trong khung | `INTEGER` hay `CHAR`, vì cả hai đều chiếm một ô |

> Muốn viết hẳn một công cụ dịch ngược thì làm theo đúng thứ tự vừa rồi: tách hàm theo `sw ra`, dựng sơ đồ các lệnh nhảy, nhận ra IF và vòng lặp, ghép lại biểu thức, rồi đặt tên tạm như `v1`, `v2`. Kết quả sẽ tính giống chương trình gốc, nhưng không thể giống từng chữ.

## 11. So sánh và kết luận

**Trình chiếu:** số lệnh RISC-V đã chạy, đo trên RARS 1.6.

| Chương trình | V1 | V2 | V3 | V2 so với V1 | V3 so với V2 |
|---|---:|---:|---:|---:|---:|
| `example2` (giai thừa đệ quy) | 3350 | 2287 | 2273 | −31,7% | −0,6% |
| `example7` | 522 | 403 | 389 | −22,8% | −3,5% |
| `example8` (mảng ba chiều) | 5132 | 3733 | 3645 | −27,3% | −2,4% |
| `example9` (thủ tục lồng nhau) | 1115 | 777 | 765 | −30,3% | −1,5% |

> Bước từ V1 sang V2 giảm rất nhiều. Bước từ V2 sang V3 giảm rất ít. Vì sao, khi số thanh ghi tăng gấp tám?
>
> Vì chương trình bình thường toàn những phép tính ngắn như `n * f(n - 1)`, ba thanh ghi gần như đã đủ. Thêm nữa, mỗi lần gọi hàm hay rẽ nhánh vẫn phải ghi hết ra bộ nhớ, có bao nhiêu thanh ghi cũng vậy.
>
> Muốn nhanh hơn nữa thì phải đổi cách làm. Ví dụ, tính sẵn `2 + 3` thành `5` ngay khi biên dịch, bớt các lần chỉnh và kiểm tra ngăn xếp, hoặc giữ cả biến trong thanh ghi.

Lưu ý khi trình bày: đây là **số lệnh**, không phải thời gian chạy. RARS là bộ mô phỏng, nên không nên nói "nhanh hơn 30%".

> Tóm lại: bản gốc làm cho đúng. V1 đưa kết quả đó sang RISC-V theo cách đơn giản nhất. V2 bỏ phần lớn các lần đi qua bộ nhớ không cần thiết. V3 đẩy ý tưởng của V2 tới giới hạn thanh ghi, và cho thấy từ đây thêm thanh ghi không còn giúp được nhiều.

## 12. Hỏi đáp

**Vì sao giữ lại V1 khi V2 tốt hơn?**
> V1 đối chiếu được từng lệnh với bytecode, nên dùng để học và gỡ lỗi. Nó cũng là mốc để đo V2 và V3.

**V2 giữ giá trị trong thanh ghi rồi, sao `sp` vẫn thay đổi mỗi lần đẩy?**
> V2 vẫn dành sẵn một ô bộ nhớ cho từng giá trị, chỉ là chưa ghi vào. Khi cần cất thì biết ngay phải cất vào đâu. Đổi lại là tốn thêm lệnh chỉnh và kiểm tra `sp`.

**Với `X := 2 + 3`, V3 có hơn V2 không?**
> Không. Cả hai đều chạy 35 lệnh, còn V1 chạy 52. Biểu thức này chỉ cần ba thanh ghi.

**Đệ quy có làm hỏng thanh ghi không?**
> Không. Trước mỗi lời gọi, mọi giá trị đang giữ được ghi ra bộ nhớ. Mỗi lần gọi lại có khung riêng để lưu địa chỉ quay về.

**Ngăn xếp của V1 và V2 khác gì nhau?**
> V1 tự tạo một vùng nhớ và cho ngăn xếp lớn dần về địa chỉ cao, đỉnh do `s1` giữ. V2 và V3 dùng `sp` của RISC-V, lớn dần về địa chỉ thấp.

## Phụ lục: lệnh để chạy thử khi trình bày

Chạy trong thư mục chứa `Makefile`. Lưu chương trình ở phần 6 thành `cong.kpl` và thay `rars.jar` bằng đường dẫn thật. Trên Windows, tên chương trình có thêm đuôi `.exe`.

```sh
make
make -f Makefile_riscv
make -f Makefile_riscv_version_2
make -f Makefile_riscv_version_3

./kplc cong.kpl cong.bin -dump
./kplc_riscv cong.kpl cong1.s
./kplc_riscv_version_2 cong.kpl cong2.s
./kplc_riscv_version_3 cong.kpl cong3.s

# "ic" in thêm số lệnh đã chạy
java -jar rars.jar nc me ic cong1.s
java -jar rars.jar nc me ic cong2.s
java -jar rars.jar nc me ic cong3.s
```
