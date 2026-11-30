// PicoRV32 testbench with PCPI ML Activation Module
// Tests all 4 activations (RELU, LRELU, SIGMOID, TANH) with 30 values each
// Results stored to data_mem: RELU(0-119), LRELU(120-239), SIGMOID(240-359), TANH(360-479)

`timescale 1 ns / 1 ps
`include "picorv32.v"
`include "pcpi_ml_activations.v"

module testbench;
    reg clk = 1;
    reg resetn = 0;
    wire trap;

    always #5 clk = ~clk;

    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("testbench_pcpi_all.vcd");
            $dumpvars(0, testbench);
        end
        repeat (100) @(posedge clk);
        resetn <= 1;
        repeat (15000) @(posedge clk);
        $finish;
    end

    wire mem_valid;
    wire mem_instr;
    reg mem_ready;
    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire [3:0] mem_wstrb;
    reg  [31:0] mem_rdata;

    // PCPI signals
    wire pcpi_valid;
    wire [31:0] pcpi_insn;
    wire [31:0] pcpi_rs1;
    wire [31:0] pcpi_rs2;
    wire pcpi_wr;
    wire [31:0] pcpi_rd;
    wire pcpi_wait;
    wire pcpi_ready;

    always @(posedge clk) begin
        if (mem_valid && mem_ready) begin
            if (mem_instr)
                $display("ifetch 0x%08x: 0x%08x", mem_addr, mem_rdata);
            else if (mem_wstrb)
                $display("write  0x%08x: 0x%08x (wstrb=%b)", mem_addr, mem_wdata, mem_wstrb);
            else
                $display("read   0x%08x: 0x%08x", mem_addr, mem_rdata);
        end
    end

    picorv32 #(
        .ENABLE_PCPI(1)
    ) uut (
        .clk         (clk        ),
        .resetn      (resetn     ),
        .trap        (trap       ),
        .mem_valid   (mem_valid  ),
        .mem_instr   (mem_instr  ),
        .mem_ready   (mem_ready  ),
        .mem_addr    (mem_addr   ),
        .mem_wdata   (mem_wdata  ),
        .mem_wstrb   (mem_wstrb  ),
        .mem_rdata   (mem_rdata  ),
        .pcpi_valid  (pcpi_valid ),
        .pcpi_insn   (pcpi_insn  ),
        .pcpi_rs1    (pcpi_rs1   ),
        .pcpi_rs2    (pcpi_rs2   ),
        .pcpi_wr     (pcpi_wr    ),
        .pcpi_rd     (pcpi_rd    ),
        .pcpi_wait   (pcpi_wait  ),
        .pcpi_ready  (pcpi_ready )
    );

    pcpi_ml_activations pcpi_ml (
        .clk         (clk        ),
        .resetn      (resetn     ),
        .pcpi_valid  (pcpi_valid ),
        .pcpi_insn   (pcpi_insn  ),
        .pcpi_rs1    (pcpi_rs1   ),
        .pcpi_rs2    (pcpi_rs2   ),
        .pcpi_wr     (pcpi_wr    ),
        .pcpi_rd     (pcpi_rd    ),
        .pcpi_wait   (pcpi_wait  ),
        .pcpi_ready  (pcpi_ready )
    );

    reg [31:0] memory [0:2047];
    reg [31:0] data_mem [0:255];
    integer mem_idx;

    initial begin
        // Auto-generated firmware for all 4 activations
        // RELU (mem[0-119]), LRELU (mem[120-239]), SIGMOID (mem[240-359]), TANH (mem[360-479])
        // Processing all 30 test values through each activation function
        
        memory[ 0] = 32'h00000213; // 0
        memory[ 1] = 32'h00000093; // 1
        memory[ 2] = 32'h0000810B; // 2
        memory[ 3] = 32'h00222023; // 3
        memory[ 4] = 32'h00100093; // 4
        memory[ 5] = 32'h0000810B; // 5
        memory[ 6] = 32'h00222223; // 6
        memory[ 7] = 32'h000000B7; // 7
        memory[ 8] = 32'hFFF08093; // 8
        memory[ 9] = 32'h0000810B; // 9
        memory[ 10] = 32'h00222423; // 10
        memory[ 11] = 32'h000100B7; // 11
        memory[ 12] = 32'h00008093; // 12
        memory[ 13] = 32'h0000810B; // 13
        memory[ 14] = 32'h00222623; // 14
        memory[ 15] = 32'hFFFF00B7; // 15
        memory[ 16] = 32'h00008093; // 16
        memory[ 17] = 32'h0000810B; // 17
        memory[ 18] = 32'h00222823; // 18
        memory[ 19] = 32'h000080B7; // 19
        memory[ 20] = 32'h00008093; // 20
        memory[ 21] = 32'h0000810B; // 21
        memory[ 22] = 32'h00222A23; // 22
        memory[ 23] = 32'hFFFF80B7; // 23
        memory[ 24] = 32'h00008093; // 24
        memory[ 25] = 32'h0000810B; // 25
        memory[ 26] = 32'h00222C23; // 26
        memory[ 27] = 32'h000800B7; // 27
        memory[ 28] = 32'h00008093; // 28
        memory[ 29] = 32'h0000810B; // 29
        memory[ 30] = 32'h00222E23; // 30
        memory[ 31] = 32'hFFF800B7; // 31
        memory[ 32] = 32'h00008093; // 32
        memory[ 33] = 32'h0000810B; // 33
        memory[ 34] = 32'h02222023; // 34
        memory[ 35] = 32'h800000B7; // 35
        memory[ 36] = 32'hD7108093; // 36
        memory[ 37] = 32'h0000810B; // 37
        memory[ 38] = 32'h02222223; // 38
        memory[ 39] = 32'h800000B7; // 39
        memory[ 40] = 32'h00008093; // 40
        memory[ 41] = 32'h0000810B; // 41
        memory[ 42] = 32'h02222423; // 42
        memory[ 43] = 32'hFFFE40B7; // 43
        memory[ 44] = 32'h63108093; // 44
        memory[ 45] = 32'h0000810B; // 45
        memory[ 46] = 32'h02222623; // 46
        memory[ 47] = 32'hFFFFC0B7; // 47
        memory[ 48] = 32'h7B008093; // 48
        memory[ 49] = 32'h0000810B; // 49
        memory[ 50] = 32'h02222823; // 50
        memory[ 51] = 32'hFFFFA0B7; // 51
        memory[ 52] = 32'h3E908093; // 52
        memory[ 53] = 32'h0000810B; // 53
        memory[ 54] = 32'h02222A23; // 54
        memory[ 55] = 32'h0003D0B7; // 55
        memory[ 56] = 32'h90308093; // 56
        memory[ 57] = 32'h0000810B; // 57
        memory[ 58] = 32'h02222C23; // 58
        memory[ 59] = 32'h000030B7; // 59
        memory[ 60] = 32'h1A108093; // 60
        memory[ 61] = 32'h0000810B; // 61
        memory[ 62] = 32'h02222E23; // 62
        memory[ 63] = 32'h000410B7; // 63
        memory[ 64] = 32'h02508093; // 64
        memory[ 65] = 32'h0000810B; // 65
        memory[ 66] = 32'h04222023; // 66
        memory[ 67] = 32'h0001F0B7; // 67
        memory[ 68] = 32'h7C908093; // 68
        memory[ 69] = 32'h0000810B; // 69
        memory[ 70] = 32'h04222223; // 70
        memory[ 71] = 32'hFFFFD0B7; // 71
        memory[ 72] = 32'h07F08093; // 72
        memory[ 73] = 32'h0000810B; // 73
        memory[ 74] = 32'h04222423; // 74
        memory[ 75] = 32'h000120B7; // 75
        memory[ 76] = 32'h35A08093; // 76
        memory[ 77] = 32'h0000810B; // 77
        memory[ 78] = 32'h04222623; // 78
        memory[ 79] = 32'h0003D0B7; // 79
        memory[ 80] = 32'hC4708093; // 80
        memory[ 81] = 32'h0000810B; // 81
        memory[ 82] = 32'h04222823; // 82
        memory[ 83] = 32'h0001B0B7; // 83
        memory[ 84] = 32'h8B708093; // 84
        memory[ 85] = 32'h0000810B; // 85
        memory[ 86] = 32'h04222A23; // 86
        memory[ 87] = 32'h0002F0B7; // 87
        memory[ 88] = 32'h8D308093; // 88
        memory[ 89] = 32'h0000810B; // 89
        memory[ 90] = 32'h04222C23; // 90
        memory[ 91] = 32'hFFFBD0B7; // 91
        memory[ 92] = 32'hADD08093; // 92
        memory[ 93] = 32'h0000810B; // 93
        memory[ 94] = 32'h04222E23; // 94
        memory[ 95] = 32'hFFFD00B7; // 95
        memory[ 96] = 32'hDFE08093; // 96
        memory[ 97] = 32'h0000810B; // 97
        memory[ 98] = 32'h06222023; // 98
        memory[ 99] = 32'hFFFB80B7; // 99
        memory[100] = 32'hFD208093; // 100
        memory[101] = 32'h0000810B; // 101
        memory[102] = 32'h06222223; // 102
        memory[103] = 32'hFFFEE0B7; // 103
        memory[104] = 32'hBCE08093; // 104
        memory[105] = 32'h0000810B; // 105
        memory[106] = 32'h06222423; // 106
        memory[107] = 32'hFFFE50B7; // 107
        memory[108] = 32'h8FC08093; // 108
        memory[109] = 32'h0000810B; // 109
        memory[110] = 32'h06222623; // 110
        memory[111] = 32'hFFFC40B7; // 111
        memory[112] = 32'hF8E08093; // 112
        memory[113] = 32'h0000810B; // 113
        memory[114] = 32'h06222823; // 114
        memory[115] = 32'h0001C0B7; // 115
        memory[116] = 32'h8A508093; // 116
        memory[117] = 32'h0000810B; // 117
        memory[118] = 32'h06222A23; // 118
        memory[119] = 32'h00000093; // 119
        memory[120] = 32'h0200810B; // 120
        memory[121] = 32'h06222C23; // 121
        memory[122] = 32'h00100093; // 122
        memory[123] = 32'h0200810B; // 123
        memory[124] = 32'h06222E23; // 124
        memory[125] = 32'h000000B7; // 125
        memory[126] = 32'hFFF08093; // 126
        memory[127] = 32'h0200810B; // 127
        memory[128] = 32'h08222023; // 128
        memory[129] = 32'h000100B7; // 129
        memory[130] = 32'h00008093; // 130
        memory[131] = 32'h0200810B; // 131
        memory[132] = 32'h08222223; // 132
        memory[133] = 32'hFFFF00B7; // 133
        memory[134] = 32'h00008093; // 134
        memory[135] = 32'h0200810B; // 135
        memory[136] = 32'h08222423; // 136
        memory[137] = 32'h000080B7; // 137
        memory[138] = 32'h00008093; // 138
        memory[139] = 32'h0200810B; // 139
        memory[140] = 32'h08222623; // 140
        memory[141] = 32'hFFFF80B7; // 141
        memory[142] = 32'h00008093; // 142
        memory[143] = 32'h0200810B; // 143
        memory[144] = 32'h08222823; // 144
        memory[145] = 32'h000800B7; // 145
        memory[146] = 32'h00008093; // 146
        memory[147] = 32'h0200810B; // 147
        memory[148] = 32'h08222A23; // 148
        memory[149] = 32'hFFF800B7; // 149
        memory[150] = 32'h00008093; // 150
        memory[151] = 32'h0200810B; // 151
        memory[152] = 32'h08222C23; // 152
        memory[153] = 32'h800000B7; // 153
        memory[154] = 32'hD7108093; // 154
        memory[155] = 32'h0200810B; // 155
        memory[156] = 32'h08222E23; // 156
        memory[157] = 32'h800000B7; // 157
        memory[158] = 32'h00008093; // 158
        memory[159] = 32'h0200810B; // 159
        memory[160] = 32'h0A222023; // 160
        memory[161] = 32'hFFFE40B7; // 161
        memory[162] = 32'h63108093; // 162
        memory[163] = 32'h0200810B; // 163
        memory[164] = 32'h0A222223; // 164
        memory[165] = 32'hFFFFC0B7; // 165
        memory[166] = 32'h7B008093; // 166
        memory[167] = 32'h0200810B; // 167
        memory[168] = 32'h0A222423; // 168
        memory[169] = 32'hFFFFA0B7; // 169
        memory[170] = 32'h3E908093; // 170
        memory[171] = 32'h0200810B; // 171
        memory[172] = 32'h0A222623; // 172
        memory[173] = 32'h0003D0B7; // 173
        memory[174] = 32'h90308093; // 174
        memory[175] = 32'h0200810B; // 175
        memory[176] = 32'h0A222823; // 176
        memory[177] = 32'h000030B7; // 177
        memory[178] = 32'h1A108093; // 178
        memory[179] = 32'h0200810B; // 179
        memory[180] = 32'h0A222A23; // 180
        memory[181] = 32'h000410B7; // 181
        memory[182] = 32'h02508093; // 182
        memory[183] = 32'h0200810B; // 183
        memory[184] = 32'h0A222C23; // 184
        memory[185] = 32'h0001F0B7; // 185
        memory[186] = 32'h7C908093; // 186
        memory[187] = 32'h0200810B; // 187
        memory[188] = 32'h0A222E23; // 188
        memory[189] = 32'hFFFFD0B7; // 189
        memory[190] = 32'h07F08093; // 190
        memory[191] = 32'h0200810B; // 191
        memory[192] = 32'h0C222023; // 192
        memory[193] = 32'h000120B7; // 193
        memory[194] = 32'h35A08093; // 194
        memory[195] = 32'h0200810B; // 195
        memory[196] = 32'h0C222223; // 196
        memory[197] = 32'h0003D0B7; // 197
        memory[198] = 32'hC4708093; // 198
        memory[199] = 32'h0200810B; // 199
        memory[200] = 32'h0C222423; // 200
        memory[201] = 32'h0001B0B7; // 201
        memory[202] = 32'h8B708093; // 202
        memory[203] = 32'h0200810B; // 203
        memory[204] = 32'h0C222623; // 204
        memory[205] = 32'h0002F0B7; // 205
        memory[206] = 32'h8D308093; // 206
        memory[207] = 32'h0200810B; // 207
        memory[208] = 32'h0C222823; // 208
        memory[209] = 32'hFFFBD0B7; // 209
        memory[210] = 32'hADD08093; // 210
        memory[211] = 32'h0200810B; // 211
        memory[212] = 32'h0C222A23; // 212
        memory[213] = 32'hFFFD00B7; // 213
        memory[214] = 32'hDFE08093; // 214
        memory[215] = 32'h0200810B; // 215
        memory[216] = 32'h0C222C23; // 216
        memory[217] = 32'hFFFB80B7; // 217
        memory[218] = 32'hFD208093; // 218
        memory[219] = 32'h0200810B; // 219
        memory[220] = 32'h0C222E23; // 220
        memory[221] = 32'hFFFEE0B7; // 221
        memory[222] = 32'hBCE08093; // 222
        memory[223] = 32'h0200810B; // 223
        memory[224] = 32'h0E222023; // 224
        memory[225] = 32'hFFFE50B7; // 225
        memory[226] = 32'h8FC08093; // 226
        memory[227] = 32'h0200810B; // 227
        memory[228] = 32'h0E222223; // 228
        memory[229] = 32'hFFFC40B7; // 229
        memory[230] = 32'hF8E08093; // 230
        memory[231] = 32'h0200810B; // 231
        memory[232] = 32'h0E222423; // 232
        memory[233] = 32'h0001C0B7; // 233
        memory[234] = 32'h8A508093; // 234
        memory[235] = 32'h0200810B; // 235
        memory[236] = 32'h0E222623; // 236
        memory[237] = 32'h00000093; // 237
        memory[238] = 32'h0400810B; // 238
        memory[239] = 32'h0E222823; // 239
        memory[240] = 32'h00100093; // 240
        memory[241] = 32'h0400810B; // 241
        memory[242] = 32'h0E222A23; // 242
        memory[243] = 32'h000000B7; // 243
        memory[244] = 32'hFFF08093; // 244
        memory[245] = 32'h0400810B; // 245
        memory[246] = 32'h0E222C23; // 246
        memory[247] = 32'h000100B7; // 247
        memory[248] = 32'h00008093; // 248
        memory[249] = 32'h0400810B; // 249
        memory[250] = 32'h0E222E23; // 250
        memory[251] = 32'hFFFF00B7; // 251
        memory[252] = 32'h00008093; // 252
        memory[253] = 32'h0400810B; // 253
        memory[254] = 32'h10222023; // 254
        memory[255] = 32'h000080B7; // 255
        memory[256] = 32'h00008093; // 256
        memory[257] = 32'h0400810B; // 257
        memory[258] = 32'h10222223; // 258
        memory[259] = 32'hFFFF80B7; // 259
        memory[260] = 32'h00008093; // 260
        memory[261] = 32'h0400810B; // 261
        memory[262] = 32'h10222423; // 262
        memory[263] = 32'h000800B7; // 263
        memory[264] = 32'h00008093; // 264
        memory[265] = 32'h0400810B; // 265
        memory[266] = 32'h10222623; // 266
        memory[267] = 32'hFFF800B7; // 267
        memory[268] = 32'h00008093; // 268
        memory[269] = 32'h0400810B; // 269
        memory[270] = 32'h10222823; // 270
        memory[271] = 32'h800000B7; // 271
        memory[272] = 32'hD7108093; // 272
        memory[273] = 32'h0400810B; // 273
        memory[274] = 32'h10222A23; // 274
        memory[275] = 32'h800000B7; // 275
        memory[276] = 32'h00008093; // 276
        memory[277] = 32'h0400810B; // 277
        memory[278] = 32'h10222C23; // 278
        memory[279] = 32'hFFFE40B7; // 279
        memory[280] = 32'h63108093; // 280
        memory[281] = 32'h0400810B; // 281
        memory[282] = 32'h10222E23; // 282
        memory[283] = 32'hFFFFC0B7; // 283
        memory[284] = 32'h7B008093; // 284
        memory[285] = 32'h0400810B; // 285
        memory[286] = 32'h12222023; // 286
        memory[287] = 32'hFFFFA0B7; // 287
        memory[288] = 32'h3E908093; // 288
        memory[289] = 32'h0400810B; // 289
        memory[290] = 32'h12222223; // 290
        memory[291] = 32'h0003D0B7; // 291
        memory[292] = 32'h90308093; // 292
        memory[293] = 32'h0400810B; // 293
        memory[294] = 32'h12222423; // 294
        memory[295] = 32'h000030B7; // 295
        memory[296] = 32'h1A108093; // 296
        memory[297] = 32'h0400810B; // 297
        memory[298] = 32'h12222623; // 298
        memory[299] = 32'h000410B7; // 299
        memory[300] = 32'h02508093; // 300
        memory[301] = 32'h0400810B; // 301
        memory[302] = 32'h12222823; // 302
        memory[303] = 32'h0001F0B7; // 303
        memory[304] = 32'h7C908093; // 304
        memory[305] = 32'h0400810B; // 305
        memory[306] = 32'h12222A23; // 306
        memory[307] = 32'hFFFFD0B7; // 307
        memory[308] = 32'h07F08093; // 308
        memory[309] = 32'h0400810B; // 309
        memory[310] = 32'h12222C23; // 310
        memory[311] = 32'h000120B7; // 311
        memory[312] = 32'h35A08093; // 312
        memory[313] = 32'h0400810B; // 313
        memory[314] = 32'h12222E23; // 314
        memory[315] = 32'h0003D0B7; // 315
        memory[316] = 32'hC4708093; // 316
        memory[317] = 32'h0400810B; // 317
        memory[318] = 32'h14222023; // 318
        memory[319] = 32'h0001B0B7; // 319
        memory[320] = 32'h8B708093; // 320
        memory[321] = 32'h0400810B; // 321
        memory[322] = 32'h14222223; // 322
        memory[323] = 32'h0002F0B7; // 323
        memory[324] = 32'h8D308093; // 324
        memory[325] = 32'h0400810B; // 325
        memory[326] = 32'h14222423; // 326
        memory[327] = 32'hFFFBD0B7; // 327
        memory[328] = 32'hADD08093; // 328
        memory[329] = 32'h0400810B; // 329
        memory[330] = 32'h14222623; // 330
        memory[331] = 32'hFFFD00B7; // 331
        memory[332] = 32'hDFE08093; // 332
        memory[333] = 32'h0400810B; // 333
        memory[334] = 32'h14222823; // 334
        memory[335] = 32'hFFFB80B7; // 335
        memory[336] = 32'hFD208093; // 336
        memory[337] = 32'h0400810B; // 337
        memory[338] = 32'h14222A23; // 338
        memory[339] = 32'hFFFEE0B7; // 339
        memory[340] = 32'hBCE08093; // 340
        memory[341] = 32'h0400810B; // 341
        memory[342] = 32'h14222C23; // 342
        memory[343] = 32'hFFFE50B7; // 343
        memory[344] = 32'h8FC08093; // 344
        memory[345] = 32'h0400810B; // 345
        memory[346] = 32'h14222E23; // 346
        memory[347] = 32'hFFFC40B7; // 347
        memory[348] = 32'hF8E08093; // 348
        memory[349] = 32'h0400810B; // 349
        memory[350] = 32'h16222023; // 350
        memory[351] = 32'h0001C0B7; // 351
        memory[352] = 32'h8A508093; // 352
        memory[353] = 32'h0400810B; // 353
        memory[354] = 32'h16222223; // 354
        memory[355] = 32'h00000093; // 355
        memory[356] = 32'h0600810B; // 356
        memory[357] = 32'h16222423; // 357
        memory[358] = 32'h00100093; // 358
        memory[359] = 32'h0600810B; // 359
        memory[360] = 32'h16222623; // 360
        memory[361] = 32'h000000B7; // 361
        memory[362] = 32'hFFF08093; // 362
        memory[363] = 32'h0600810B; // 363
        memory[364] = 32'h16222823; // 364
        memory[365] = 32'h000100B7; // 365
        memory[366] = 32'h00008093; // 366
        memory[367] = 32'h0600810B; // 367
        memory[368] = 32'h16222A23; // 368
        memory[369] = 32'hFFFF00B7; // 369
        memory[370] = 32'h00008093; // 370
        memory[371] = 32'h0600810B; // 371
        memory[372] = 32'h16222C23; // 372
        memory[373] = 32'h000080B7; // 373
        memory[374] = 32'h00008093; // 374
        memory[375] = 32'h0600810B; // 375
        memory[376] = 32'h16222E23; // 376
        memory[377] = 32'hFFFF80B7; // 377
        memory[378] = 32'h00008093; // 378
        memory[379] = 32'h0600810B; // 379
        memory[380] = 32'h18222023; // 380
        memory[381] = 32'h000800B7; // 381
        memory[382] = 32'h00008093; // 382
        memory[383] = 32'h0600810B; // 383
        memory[384] = 32'h18222223; // 384
        memory[385] = 32'hFFF800B7; // 385
        memory[386] = 32'h00008093; // 386
        memory[387] = 32'h0600810B; // 387
        memory[388] = 32'h18222423; // 388
        memory[389] = 32'h800000B7; // 389
        memory[390] = 32'hD7108093; // 390
        memory[391] = 32'h0600810B; // 391
        memory[392] = 32'h18222623; // 392
        memory[393] = 32'h800000B7; // 393
        memory[394] = 32'h00008093; // 394
        memory[395] = 32'h0600810B; // 395
        memory[396] = 32'h18222823; // 396
        memory[397] = 32'hFFFE40B7; // 397
        memory[398] = 32'h63108093; // 398
        memory[399] = 32'h0600810B; // 399
        memory[400] = 32'h18222A23; // 400
        memory[401] = 32'hFFFFC0B7; // 401
        memory[402] = 32'h7B008093; // 402
        memory[403] = 32'h0600810B; // 403
        memory[404] = 32'h18222C23; // 404
        memory[405] = 32'hFFFFA0B7; // 405
        memory[406] = 32'h3E908093; // 406
        memory[407] = 32'h0600810B; // 407
        memory[408] = 32'h18222E23; // 408
        memory[409] = 32'h0003D0B7; // 409
        memory[410] = 32'h90308093; // 410
        memory[411] = 32'h0600810B; // 411
        memory[412] = 32'h1A222023; // 412
        memory[413] = 32'h000030B7; // 413
        memory[414] = 32'h1A108093; // 414
        memory[415] = 32'h0600810B; // 415
        memory[416] = 32'h1A222223; // 416
        memory[417] = 32'h000410B7; // 417
        memory[418] = 32'h02508093; // 418
        memory[419] = 32'h0600810B; // 419
        memory[420] = 32'h1A222423; // 420
        memory[421] = 32'h0001F0B7; // 421
        memory[422] = 32'h7C908093; // 422
        memory[423] = 32'h0600810B; // 423
        memory[424] = 32'h1A222623; // 424
        memory[425] = 32'hFFFFD0B7; // 425
        memory[426] = 32'h07F08093; // 426
        memory[427] = 32'h0600810B; // 427
        memory[428] = 32'h1A222823; // 428
        memory[429] = 32'h000120B7; // 429
        memory[430] = 32'h35A08093; // 430
        memory[431] = 32'h0600810B; // 431
        memory[432] = 32'h1A222A23; // 432
        memory[433] = 32'h0003D0B7; // 433
        memory[434] = 32'hC4708093; // 434
        memory[435] = 32'h0600810B; // 435
        memory[436] = 32'h1A222C23; // 436
        memory[437] = 32'h0001B0B7; // 437
        memory[438] = 32'h8B708093; // 438
        memory[439] = 32'h0600810B; // 439
        memory[440] = 32'h1A222E23; // 440
        memory[441] = 32'h0002F0B7; // 441
        memory[442] = 32'h8D308093; // 442
        memory[443] = 32'h0600810B; // 443
        memory[444] = 32'h1C222023; // 444
        memory[445] = 32'hFFFBD0B7; // 445
        memory[446] = 32'hADD08093; // 446
        memory[447] = 32'h0600810B; // 447
        memory[448] = 32'h1C222223; // 448
        memory[449] = 32'hFFFD00B7; // 449
        memory[450] = 32'hDFE08093; // 450
        memory[451] = 32'h0600810B; // 451
        memory[452] = 32'h1C222423; // 452
        memory[453] = 32'hFFFB80B7; // 453
        memory[454] = 32'hFD208093; // 454
        memory[455] = 32'h0600810B; // 455
        memory[456] = 32'h1C222623; // 456
        memory[457] = 32'hFFFEE0B7; // 457
        memory[458] = 32'hBCE08093; // 458
        memory[459] = 32'h0600810B; // 459
        memory[460] = 32'h1C222823; // 460
        memory[461] = 32'hFFFE50B7; // 461
        memory[462] = 32'h8FC08093; // 462
        memory[463] = 32'h0600810B; // 463
        memory[464] = 32'h1C222A23; // 464
        memory[465] = 32'hFFFC40B7; // 465
        memory[466] = 32'hF8E08093; // 466
        memory[467] = 32'h0600810B; // 467
        memory[468] = 32'h1C222C23; // 468
        memory[469] = 32'h0001C0B7; // 469
        memory[470] = 32'h8A508093; // 470
        memory[471] = 32'h0600810B; // 471
        memory[472] = 32'h1C222E23; // 472
        memory[473] = 32'hFF1FF06F; // 473

    end

    always @(posedge clk) begin
        mem_ready <= 0;
        if (mem_valid && !mem_ready) begin
            if (mem_addr < 8192) begin
                mem_ready <= 1;
                mem_rdata <= memory[mem_addr >> 2];
                if (mem_wstrb[0]) memory[mem_addr >> 2][ 7: 0] <= mem_wdata[ 7: 0];
                if (mem_wstrb[1]) memory[mem_addr >> 2][15: 8] <= mem_wdata[15: 8];
                if (mem_wstrb[2]) memory[mem_addr >> 2][23:16] <= mem_wdata[23:16];
                if (mem_wstrb[3]) memory[mem_addr >> 2][31:24] <= mem_wdata[31:24];
            end
        end
    end

    // Monitor for results written to data memory
    always @(posedge clk) begin
        if (mem_valid && mem_ready && mem_wstrb != 4'h0) begin
            if (mem_addr[31:10] == 22'h000 && mem_addr[9:2] < 120) begin
                mem_idx = mem_addr[7:2];
                $display("Result[%3d] @ 0x%03x = 0x%08x", mem_idx, mem_addr, mem_wdata);
            end
        end
    end

endmodule
