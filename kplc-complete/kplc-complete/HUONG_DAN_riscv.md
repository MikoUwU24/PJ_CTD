# Sinh hợp ngữ RISC-V cho KPL

## Biên dịch và chạy

Cần GCC, GNU Make và Java 8 trở lên. Các ví dụ dùng RARS 1.6. Chạy lệnh trong thư mục chứa `Makefile_riscv`. [Tải RARS 1.6](https://github.com/TheThirdOne/rars/releases/tag/v1.6)

Trên Linux, macOS hoặc WSL, dùng ví dụ đệ quy có sẵn.

```sh
make -f Makefile_riscv
./kplc_riscv tests/example2.kpl example2.s -dump
java -jar /path/to/rars.jar nc me example2.s
```

Trên Windows với GNU Make và GCC trong `PATH`, chạy trong PowerShell.

```powershell
make -f Makefile_riscv
.\kplc_riscv.exe tests/example2.kpl example2.s -dump
java -jar "C:\duong-dan\rars.jar" nc me example2.s
```

`-dump` in hợp ngữ ra màn hình. Bỏ cờ này nếu chỉ cần lưu tệp. Chương trình ví dụ in một dòng trống rồi đến các số `1, 2, 6, 24, 120, 720, 5040`, mỗi số trên một dòng. Có thể mở `example2.s` trong giao diện RARS, chọn **Assemble** rồi **Go**.

Dùng `-vm` để xuất bytecode cho `kplrun`. Kết hợp với `-dump` để xem lệnh trung gian và đối chiếu với hợp ngữ.

```sh
./kplc_riscv tests/example2.kpl example2.bin -vm -dump
```

## Từ mã nguồn đến hợp ngữ

```text
Tệp .kpl → phân tích KPL → gen* → CodeBlock → writeRiscvCode → tệp .s → RARS
                                     └─ (-vm) serialize → tệp .bin → kplrun
```

| Tệp | Vị trí nên đọc khi vấn đáp |
| --- | --- |
| `reader.c`, `scanner.c` | `readChar` đọc ký tự. `getValidToken` cung cấp token cho parser |
| `parser.c` | `compileAssignSt`, `compileIfSt`, `compileForSt`, `compileIndexes` cho thấy thứ tự gọi `gen*` |
| `symtab.c`, `semantics.c` | `declareObject` cấp offset trong khung. `lookupObject` tra tên qua các phạm vi. `checkTypeEquality` kiểm tra kiểu |
| `codegen.c` | `genLA`, `genCALL` ghi lệnh trung gian. `updateJ`, `updateFJ` điền nhãn đích |
| `main_riscv.c` | `main` chọn dạng đầu ra và xử lý `-dump` |
| `codegen_riscv.c` | `writeRiscvCode` kiểm tra đích nhảy và đánh dấu điểm vào hàm, rồi gọi `emitInstruction` để sinh RV32IM cho từng lệnh |

Hợp ngữ có phần `.data` chứa ngăn xếp và các vùng đệm, phần `.text` chứa `main`, các nhãn `kpl_L_<số_lệnh>` và mã hỗ trợ lúc chạy. `main` khởi tạo các thanh ghi trước khi chạy lệnh KPL đầu tiên.

Ngăn xếp KPL có sức chứa 2.048 ô, mỗi ô rộng 4 byte. `s0` trỏ tới đầu khung hiện tại, `s1` trỏ tới ô trống kế tiếp, `s2` trỏ tới đầu vùng ngăn xếp và `s3` đánh dấu giới hạn trên. Ô trên cùng nằm ở `-4(s1)`. Khi đẩy thêm dữ liệu, `s1` tăng 4. Thủ tục đọc số dùng `sp` để lưu `ra` trong lúc gọi hàm đọc byte.

Mã sinh dùng `ra` cho địa chỉ quay về và các thanh ghi `t` cho giá trị tạm. Bố cục khung và cách truyền tham số qua ngăn xếp là quy ước nội bộ của KPL. [Quy ước thanh ghi RISC-V](https://riscv-non-isa.github.io/riscv-elf-psabi-doc/#_integer_register_convention)

| Lệnh trung gian | Cách thực hiện trên RV32IM |
| --- | --- |
| `LC`, `LA`, `LV` | Đẩy hằng, địa chỉ theo word hoặc giá trị của biến |
| `LI`, `ST` | Đọc gián tiếp qua địa chỉ hoặc cất giá trị vào địa chỉ |
| `AD`, `SB`, `ML`, `DV` | Dùng `add`, `sub`, `mul`, `div` trên hai toán hạng ở đỉnh ngăn xếp |
| `EQ`, `NE`, `GT`, `GE`, `LT`, `LE` | So sánh hai toán hạng, đặt kết quả `0` hoặc `1` |
| `J`, `FJ` | Nhảy đến nhãn đích. `FJ` lấy kết quả so sánh khỏi ngăn xếp và nhảy khi kết quả bằng `0` |

Lưu đoạn sau thành `cong.kpl` để theo dõi một phép gán từ mã KPL đến hợp ngữ.

```pascal
PROGRAM CONG;
VAR X : INTEGER;
BEGIN
  X := 2 + 3;
  CALL WRITEI(X)
END.
```

Chạy `./kplc_riscv cong.kpl cong.s -dump`. Phép gán tương ứng với `LA 0,4`, `LC 2`, `LC 3`, `AD` và `ST`. Sau khi đẩy địa chỉ `X` và hai hằng, `AD` đọc `2` và `3` rồi đặt `5` lên đỉnh. `ST` lấy `5` cùng địa chỉ của `X` rồi ghi bằng `sw`. Chạy `cong.s` trong RARS sẽ in `5`.

Đoạn dưới đây được trích từ `cong.s`. `AD` lấy toán hạng trái ở `-8(s1)` và toán hạng phải ở `-4(s1)`. Sau phép cộng, ngăn xếp giữ chỉ số ô của `X` và kết quả `5`. `ST` đổi chỉ số sang địa chỉ byte, ghi kết quả rồi giảm `s1` để bỏ hai ô tạm.

```asm
kpl_L_5: # AD
    lw t0, -8(s1)
    lw t1, -4(s1)
    addi s1, s1, -4
    add t0, t0, t1
    sw t0, -4(s1)
kpl_L_6: # ST
    lw t0, -8(s1)
    lw t1, -4(s1)
    slli t0, t0, 2
    add t0, s2, t0
    sw t1, 0(t0)
    addi s1, s1, -8
```

### Rẽ nhánh và vòng lặp

Các nhãn tượng trưng dưới đây tương ứng với các địa chỉ lệnh trong `CodeBlock`.

```text
IF điều_kiện THEN S1 ELSE S2          FOR I := e1 TO e2 DO S

    tính điều_kiện                         I := e1, giữ địa chỉ I và nạp I
    FJ L_else                          L_test:
    S1                                     tính e2, so sánh I <= e2
    J L_end                                FJ L_exit
L_else:                                    S
    S2                                     I := I + 1, nạp I
L_end:                                     J L_test
                                       L_exit:
                                           DCT 1  (bỏ địa chỉ I)
```

`WHILE` đặt nhãn quay lại ngay trước phần tính điều kiện. Trong `FOR`, vị trí `L_test` khiến biểu thức sau `TO` được tính lại ở mỗi lần kiểm tra. Địa chỉ của biến đếm nằm trên ngăn xếp đến `L_exit` để thân vòng lặp có thể tăng biến đếm.

Trong `example7`, `LE` đặt kết quả của `n <= 7` lên đỉnh ngăn xếp. Đoạn hợp ngữ sinh cho `FJ` lấy kết quả đó khỏi ngăn xếp. Nếu đúng, `bnez` đưa luồng chạy qua lệnh `j` và vào thân vòng lặp. Nếu sai, `j` đi tới `DCT 1` ở `kpl_L_23` để bỏ địa chỉ của `n`.

```asm
kpl_L_10: # FJ
    lw t0, -4(s1)
    addi s1, s1, -4
    bnez t0, kpl_branch_skip_10
    j kpl_L_23
kpl_branch_skip_10:
```

### Địa chỉ phần tử mảng

Địa chỉ KPL là chỉ số ô tính từ `s2`. `LA` lấy địa chỉ byte trừ `s2` rồi chia cho 4. Trong `example8`, mảng `A` có kích thước 10 × 10 × 10. Mỗi lát theo `i` chiếm 100 ô, mỗi hàng theo `j` chiếm 10 ô. Vì vậy `A(.i.)(.j.)(.k.)` cách đầu mảng `100*i + 10*j + k` ô. Chẳng hạn `A(.1.)(.1.)(.1.)` cách đầu mảng 111 ô, tức 444 byte. `LI` và `ST` dùng `slli` để nhân chỉ số ô với 4 rồi cộng `s2` trước khi đọc hoặc ghi.

## Thủ tục, hàm và phạm vi lồng nhau

Mỗi lần gọi tạo một khung trên ngăn xếp KPL.

| Độ lệch byte từ `s0` | Nội dung |
| --- | --- |
| 0 | Giá trị trả về của hàm |
| 4 | Dynamic link, địa chỉ khung nơi gọi |
| 8 | Địa chỉ trở về, lưu từ `ra` |
| 12 | Static link, địa chỉ khung của phạm vi bao ngoài theo khai báo |
| 16 trở đi | Các tham số rồi đến các biến cục bộ |

1. Bên gọi dành bốn ô đầu, tính đối số theo thứ tự và đẩy mỗi đối số vào một ô. Tham số thường nhận một giá trị. Tham số `VAR` nhận địa chỉ để bên được gọi đọc hoặc sửa đúng biến của bên gọi.
2. `DCT` đưa `s1` về đầu khung mới và giữ các đối số trong bộ nhớ. `CALL` ghi hai liên kết, chuyển `s0` sang khung mới rồi dùng `jal`. Ở nhãn đích, mã lưu `ra` vào khung. Sau đó, lệnh `INT` của thân hàm hoặc thủ tục đặt `s1` sau các tham số và biến cục bộ.
3. `EP` khôi phục khung bên gọi và dọn cả khung thủ tục. `EF` giữ lại một ô giá trị trả về trên đỉnh ngăn xếp. Cả hai nạp lại `ra` và dùng `ret`.

Gọi `b` là địa chỉ ô trống kế tiếp của bên gọi trước khi dành chỗ cho một lời gọi. Theo thứ tự địa chỉ tăng dần, ngăn xếp thay đổi như sau.

```text
Trước khi gọi    [dữ liệu bên gọi] | b ← s1
Trong thân hàm   [dữ liệu bên gọi] | b: [kết quả][DL][ra][SL][tham số][biến] | ← s1
Sau EF           [dữ liệu bên gọi] | b: [kết quả] | b+4 ← s1
Sau EP           [dữ liệu bên gọi] | b ← s1
```

Trong `example2`, `F(3)` giữ `3` trên ngăn xếp trong khi gọi `F(2)`. Các lời gọi tiếp tục đến `F(0)`, khi đó ô trả về nhận `1`. Khi quay lui, mỗi `EF` đưa kết quả lên đỉnh ngăn xếp của bên gọi. Lệnh `ML` trong lượt gọi đang chờ lấy giá trị `n` đã giữ và kết quả vừa trả về. Các lượt lần lượt tính `1 * 1`, `2 * 1` và `3 * 2`, nên `F(3)` trả về `6`.

Đây là lời gọi đệ quy trong `example2`. `lw t0, 12(s0)` lấy static link của khung `F` hiện tại, trỏ về khung chương trình chính nơi `F` được khai báo. `sw s0, 4(s1)` lưu địa chỉ khung `F` hiện tại làm dynamic link của lần gọi mới.

```asm
kpl_L_18: # CALL
    lw t0, 12(s0)
    sw s0, 4(s1)
    sw t0, 12(s1)
    mv s0, s1
    jal kpl_L_1
```

Trong `example9`, thủ tục `psum2` gọi thủ tục `psum1`. Dynamic link của `psum1` trỏ tới khung `psum2`. Hai thủ tục được khai báo bên trong `fsum` nên static link của `psum1` trỏ tới khung `fsum`. `psum1` đi qua một static link để gán ô trả về của `fsum` và đi qua hai static link để đọc biến `t` ở chương trình chính.

`fsum` gọi `psum2(n, s)` với `s` là biến cục bộ của `fsum`. Ô tham số `VAR s` trong `psum2` chứa chỉ số ô nhớ của `s` bên `fsum`. Khi đọc, mã nạp chỉ số rồi dùng `LI` lấy giá trị. Khi gán, `ST` dùng chính chỉ số đó để sửa ô của `fsum`. Liên kết phạm vi và kiểu truyền `VAR` giải quyết hai việc riêng trong cùng một chương trình.

## Nhập, xuất và kiểm thử

| Lệnh KPL | Lời gọi RARS |
| --- | --- |
| `READI`, `READC` | `ecall 63` đọc từ đầu vào chuẩn qua bộ đệm chung |
| `WRITEI` | `ecall 1` in số nguyên |
| `WRITEC` | `ecall 64` ghi một byte ra đầu ra chuẩn |
| `WRITELN` | `ecall 11` in ký tự xuống dòng |

`READI` bỏ khoảng trắng đứng trước số, xử lý dấu và đọc các chữ số. Ký tự đầu tiên sau số ở lại trong bộ đệm để lần đọc tiếp theo sử dụng. Ví dụ nhập `5 A`, thì `READI` đọc `5`, `READC` tiếp theo đọc dấu cách và lần `READC` sau nữa đọc `A`. Cách đọc theo luồng cũng cho phép nhập `abcd` cho bốn lần `READC` liên tiếp. [Các lời gọi hệ thống của RARS](https://github.com/TheThirdOne/rars/wiki/Environment-Calls)

Trong hợp ngữ, `kpl_read_byte` giữ vị trí đọc và số byte đã nạp vào bộ đệm 128 byte. Khi vị trí đọc chạm số byte đã nạp, hàm gọi lại `ecall 63`. `kpl_read_integer` đọc từng byte, tích lũy `giá_trị × 10 + chữ_số`, rồi lùi vị trí đọc một byte nếu vừa gặp ký tự phân cách. `READI` nhận số nguyên có dấu trong phạm vi 32 bit.

Mã sinh kiểm tra mẫu số trước `div` và kiểm tra `s1` trước khi ghi thêm vào ngăn xếp. Khi chia cho 0, tràn ngăn xếp, hết dữ liệu cần đọc hoặc gặp đầu vào sai dạng, RARS in thông báo lỗi và trả mã thoát `1`.

Chạy bộ kiểm thử với Python 3, GCC, Java và đường dẫn tới tệp JAR.

```sh
make -f Makefile_riscv test RARS_JAR="/path/to/rars.jar"
```

Bộ kiểm thử đối chiếu bytecode của chín ví dụ gốc với tệp chuẩn, rồi đối chiếu đầu ra của máy ảo và RARS với cùng dữ liệu vào. Dòng nhắc thoát do chương trình `kplrun` in được bỏ trước khi so sánh. Bản VM tham chiếu tạm trên Windows mở bytecode ở chế độ nhị phân và giữ dữ liệu stdin đã đọc trước để đối chiếu theo hành vi của VM trên Linux.

Trong `example4`, hàm `SUM` thiếu phép gán giá trị trả về. Với dữ liệu mẫu, lời gọi giữ lại giá trị `1` sẵn có trong ô trả về, vì vậy kết quả gồm `10`, `20`, `30` trên ba dòng rồi `1`.

## Chạy từng bước và ôn vấn đáp

Mở `cong.s` trong RARS và chọn **Run → Assemble**. Dùng **Run → Step** (`F7`) để chạy từng lệnh và xem `s0`, `s1` cùng các thanh ghi `t` trong bảng **Registers**. Trước `ST`, hai ô ngay dưới `s1` giữ chỉ số ô của `X` và giá trị `5`. Sau lệnh `sw` thực hiện phép gán, kiểm tra ô tại địa chỉ `s0 + 16` trong bảng **Data Segment**. [Các nút chạy và chạy từng bước của RARS](https://github.com/TheThirdOne/rars/blob/master/src/rars/venus/VenusUI.java)

- **Tại sao vẫn dùng `CodeBlock`?** Địa chỉ nhảy đã được tính trong quá trình phân tích. Việc dùng lại chúng giúp đối chiếu từng lệnh trung gian với hợp ngữ khi gỡ lỗi.
- **Tại sao `FJ` lại có `bnez`?** `bnez` nhảy qua lệnh `j` khi điều kiện đúng. Khi điều kiện sai, `j` thực hiện bước nhảy dài hơn đến nhãn đích.
- **Điều gì xảy ra nếu dùng chung một ô lưu `ra`?** Lần gọi đệ quy tiếp theo ghi đè địa chỉ trở về của lần gọi trước. Khung riêng cho từng lần gọi giữ được cả hai địa chỉ.
- **Vì sao `READI` dùng bộ đệm riêng?** `ecall 5` trong RARS CLI lấy cả dòng. Máy ngăn xếp đọc từng số từ luồng, nên `5 3` phải dùng được cho hai lần `READI`. [Cách RARS đọc đầu vào](https://github.com/TheThirdOne/rars/blob/master/src/rars/util/SystemIO.java)
