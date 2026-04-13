`timescale  1ns/1ps
`define     CLK_PERIOD  20

module  tb_sync_fifo;

parameter   DATA_WIDTH  = 8     ;
parameter   DATA_DEEPTH = 128   ;  

reg                                         sys_clk                     ;
reg                                         sys_rst_n                   ;
reg                                         wren                        ;
reg             [DATA_WIDTH - 1 : 0]        wdata                       ;
reg                                         ren                         ;
wire            [DATA_WIDTH - 1 : 0]        rdata                       ;
wire                                        full                        ;
wire                                        empty                       ;

integer                                     i                           ;
 
initial begin
    sys_clk = 0                                   ;
    forever begin
        #(`CLK_PERIOD/2) sys_clk = ~sys_clk  ;
    end
end

initial begin
    sys_rst_n = 0                 ;
    repeat(20) @(posedge sys_clk) ;
    sys_rst_n = 1                 ;
end

initial begin
    wren  = 0    ;
    wdata = 0    ;   
    ren   = 0    ;
    repeat(30) @(posedge sys_clk)   ;
    #1           ;

    for(i=10; i<100; i = i + 1)  Gen_wr_fifo(i)  ;
    wren  = 0    ;
    repeat(30) @(posedge sys_clk)   ;
    #1           ;

    ren   = 1    ;
    for(i=100; i<200; i = i + 1)  Gen_wr_fifo(i)  ;
    ren   = 0    ;
    wren  = 0    ;
    repeat(30) @(posedge sys_clk)   ;
    #1           ;

    repeat(90)  Gen_rd_fifo()        ;
    ren  = 0                         ;
    repeat(100) @(posedge sys_clk)   ;
    $finish();
end

// 添加 FSDB 波形转储
initial begin
    $fsdbDumpfile("waveform.fsdb");          // 波形文件名
    $fsdbDumpvars(0, tb_sync_fifo);          // 转储所有层次
end

sync_fifo #(
    .DATA_WIDTH         (DATA_WIDTH     )   ,
    .DATA_DEEPTH        (DATA_DEEPTH    )       
) u_sync_fifo(
    .i_sys_clk          (sys_clk    )       ,
    .i_sys_rst_n        (sys_rst_n  )       ,

    .i_ren              (ren        )       ,
    .i_wren             (wren       )       ,
    .i_wdata            (wdata      )       ,
    .o_rdata            (rdata      )       ,
    .o_full             (full       )       ,
    .o_empty            (empty      )    
) ;

task Gen_wr_fifo;
    input   [DATA_WIDTH - 1 : 0] wr_data  ;
    begin
        wren = 1        ;
        wdata = wr_data ;
        #(`CLK_PERIOD)  ;
    end
endtask

task Gen_rd_fifo;
    begin
        ren = 1         ;
        #(`CLK_PERIOD)  ;
    end
endtask

endmodule