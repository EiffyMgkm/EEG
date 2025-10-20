%% 预处理 初始化与文件读取
clear all;
clc;
close all;
 File = 'F:\\数据\尝试\';
 savepath= 'F:\\数据\尝试\ICA\';
 mkdir(savepath);
 dataname = data_load(File,'mat');
 %% 滤波  
 fre = [1 45]; %滤波范围EEG
 filter_order =150; %置滤波器阶数
 load('matlab.mat');      %% 为了后面channel加载通道位置信息文件                                                                                                
% % 'Fp1','Fpz','Fp2','F7','F3','Fz','F4','F8','T7','C3','Cz','C4','T8','P7','P3','Pz','P4','P8','O1','O2','Oz'
for Sub = 1:length(dataname)     %记得每次改，处理每一个.mat文件                                                                                                  %9
      load([File,dataname{Sub}])

     Data_Filt = eegfilt(EEG.data,1000,fre(1),fre(2),0,filter_order); % 1000Hz采样下滤波
     EEG.data = Data_Filt; % 替换原始数据
%         EEG = pop_eegfiltnew(EEG, fre(1), fre(2))另一种处理函数;

        eegplot(EEG.data,'srate',1000,'winlength',6,'spacing',50);
%    可视化查看滤波后数据;

      
      aaa = EEG.event;  %%      防止去眼电后被改，备份事件标签，后面ICA会清除它
      
%        eegplot(EEG.data,'srate',1000,'winlength',6,'spacing',50);     %画信号                                                                %close
% %% 去眼电   ICA                                                                                                         %方法
% % 'Fp1','Fpz','Fp2','F7','F3','Fz','F4','F8','T7','C3','Cz','C4','T8','P7','P3','Pz','P4','P8','O1','O2','Oz'
     EEG.srate = 1000;   % 设定采样率
     EEG.trials = 1;     % 单试次数据
     EEG.pnts = size(EEG.data,2);    % 数据点数量
     EEG.setname = [];    
     EEG.icachansind = []; % 清除ICA相关字段（初始化）
        EEG.nbchan = size(EEG.data,1);   % 通道数
        EEG.icawinv = [];  EEG.icaact = [];                EEG.icasphere = [];       EEG.icaweights = [];
        EEG.xmax = length(EEG.data)/EEG.srate;             EEG.xmin = 1/EEG.srate;         EEG.filename = [];        EEG.filepath = [];
        EEG.chanlocs=[];
        EEG.chanlocs=EEG_sample.chanlocs;
        EEG.chanlocs(1)  = EEG_sample.chanlocs(1);         %EEG.chanlocs(2)  = EEG_sample.chanlocs(33);
        EEG.chanlocs(2)  = EEG_sample.chanlocs(34);         EEG.chanlocs(3)  = EEG_sample.chanlocs(7);
        EEG.chanlocs(4)  = EEG_sample.chanlocs(5);       % EEG.chanlocs(6)  = EEG_sample.chanlocs(38);
        EEG.chanlocs(5)  = EEG_sample.chanlocs(40);        EEG.chanlocs(6)  = EEG_sample.chanlocs(42);
        EEG.chanlocs(7)  = EEG_sample.chanlocs(15);        EEG.chanlocs(8) = EEG_sample.chanlocs(13);
        EEG.chanlocs(9) = EEG_sample.chanlocs(48);         EEG.chanlocs(10) = EEG_sample.chanlocs(50);
        EEG.chanlocs(11) = EEG_sample.chanlocs(52);        EEG.chanlocs(12) = EEG_sample.chanlocs(23);
        EEG.chanlocs(13) = EEG_sample.chanlocs(21);        EEG.chanlocs(14) = EEG_sample.chanlocs(31);
        EEG.chanlocs(15) = EEG_sample.chanlocs(58);        EEG.chanlocs(16) = EEG_sample.chanlocs(60);
        EEG.chanlocs(17) = EEG_sample.chanlocs(27);        EEG.chanlocs(18) = EEG_sample.chanlocs(64);
        EEG.chanlocs(19) = EEG_sample.chanlocs(29);
        EEG.chanlocs(20:end)=[];%导联变了需要修改， 手动对齐19导通道位置 不然chanlocs读不进去
%         EEG = rmfield(EEG,'electloc');
        EEG = pop_runica( EEG, 'icatype', 'runica');
        % find artefact compponents wiht adjust toolbox
        %用 ADJUST 工具识别伪迹成分
        report_filename = sprintf( '%s_adjreport.txt',[dataname{Sub}(1:end-4)]);
        EEG = interface_ADJ(EEG ,report_filename); % 自动标记ICA中的眼电、肌电等伪迹
        
        % 展示组件图（如果没有自动弹出）pop_selectcomps(EEG, 1:size(EEG.icaweights,1));

        % remove bad components
%% 先到这一步，然后选错误的成分，然后拖拽执行程序（（需要人工判断,具体如何判断可以看链接学习 ））https://blog.csdn.net/qq_40735196/article/details/133901984
         bad_comps = []; 
         bad_comps = [7,8];  %红色表示可能是眼电，没有参考价值，中间前额是眼电。  两次eegplot是为了比较去眼电的效果。  
        EEG = pop_subcomp( EEG, bad_comps, 0); 
         eegplot(EEG.data,'srate',1000,'winlength',6,'spacing',50);   % 查看去伪迹后效果 %画图用的
%         save([savepath,dataname{i}(1:end-4),'ICA.mat'],'EEG');
     %   eegplot(EEG.data,'srate',250,'winlength',6,'spacing',50);   
        
%% 分段存储, 提取标签和时间
     
     EEG.urevent = aaa;
     
        
     data_LB=EEG.data;   %% 任务段的选取  每个依次改
%% 分段，将连续数据分段，每段5秒 ，这种情况便于后续更深层次的处理
     fs=1000;
     segtime = 5;      % 每5秒一段                                                                                                              %5s
     data_sect=[1 fs*segtime];
     for k=1:fix(length(data_LB)/(5*fs))
         Point=5*fs*(k-1);
         Sect_Data{k}(:,:)=data_LB(:,Point+data_sect(1):Point+data_sect(2));
     end
     
     
%       %% 分段
%      在 MATLAB 中，EEG数据通常是一个二维矩阵：data_LB: 大小为 [通道数 × 时间点数]
%  例如：如果有19个通道，1分钟的采样率是1000Hz，那总共就是 [19 x 60000]。fs = 1000：表示数据的采样频率是 1000Hz（每秒有1000个采样点）；
% fs * segtime = 1000 × 5 = 5000 表示 每段包含5000个采样点
% 所以 data_sect = [1 5000] 表示：从第1个点开始，到第5000个点结束
% length(data_LB) 是 EEG 数据的 总时间点数；
% 5*fs = 每段段 5000 点；
% 所以 length(data_LB)/(5*fs) 就是 总共可以分多少个 5 秒段；
% fix(...) 表示向下取整，避免最后一段不足5秒造成错误；
% 循环 k 是每一段的编号。
% 以 k = 1 时为例）：
% k = 1：Point = 5×1000×(1-1) = 0
% data_LB(:, Point + 1 : Point + 5000) = data_LB(:, 1:5000)：取第一段
% 再比如 k = 2：
% Point = 5×1000×(2-1) = 5000
% data_LB(:, 5001:10000)：取第二段
% 依此类推，每次取 5000 个点，形成一个 5 秒段落。

     
     
     
%% 去除伪迹                                                                                                 
%      EEG信号的正常范围一般在 ±50μV 左右，100μV 是一个比较常见的阈值，超过这个值的信号很可能是眼电、肌电或其他运动伪迹。
     %直接把不好的trial扔掉(pre)
     Treshold=100;num = 0;
     for j=1:length(Sect_Data) %遍历每一个 5 秒段
         if max(max(abs(Sect_Data{j})))>=Treshold
%              abs(...)：先取绝对值（只关心幅度不管正负）
%                  max(max(...))：找出这个段落中 所有通道所有时间点 的最大值
%                  如果这个最大值 ≥100，就说明这段信号有强烈伪迹（比如打了个喷嚏、眨眼、大动作）
             Sect_Data{j}=[];
         else
             num=num+1;
            Data_Sect{num}=Sect_Data{j}; % 放入最终的数据集合
         end
     end
     if size(Data_Sect,2)~=0
         Data_Sect(cellfun(@isempty,Data_Sect))=[];  % cellfun(@isempty, Data_Sect) 是检查哪些cell是空的；删除空段
     else 
         Data_Sect=0;  % 如果没有任何段落通过筛选，就赋值0
     end
     save([savepath,dataname{Sub}(1:end-7),'ica.mat'],'Data_Sect');  %在这里改名字，'task1_pre.mat'
      %eegplot(Data_Sect{17},'srate',250,'winlength',6,'spacing',50);
%      Data_Sect=[]; Sect_Data=[];data_LB=[];Data_Filt=[];EEG.data=[];
%   
close all;





end





clear all
clc
% 检查看某一段信号质量
eegplot(Data_Sect{1},'srate',1000,'winlength',6,'spacing',50);









  
