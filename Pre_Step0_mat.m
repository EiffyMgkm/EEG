%% 数据格式的转换，程序不分前后。set->mat。提取对应的21导联。
clear all;
clc;
close all;
foldername = 'F:\\数据\';
savepath='F:\\数据\尝试\';mkdir(savepath);

file=dir(fullfile(foldername,'*.set'));
%file=dir(fullfile(foldername,'*.cnt'))这一步是将文件夹当中set文件读取出来;
keyword={file.name};
% 将文件夹中每一个文件做单独的读取
for sub = 1:length(keyword)

EEG = pop_loadset([foldername,keyword{sub}]);     
%EEG = loadcnt([foldername,keyword{sub}]);      %信息都在里面
%eegchan21 = EEG.data([1:8 14:18 24:28 30 31 63],:);   %取21导出来
eegchan19 = EEG.data([1 31 3 2 29 30 8 7 24 23 25 14 13 12 18 19 15 16 17],:);   %取19导出来
%eegchan21 = EEG.data([1 18 2 20:24 28:31 17 51:55 59 60 46],:);   %取21导出来
clear EEG.data
EEG.data = eegchan19;                           %再赋值进去
save([savepath,keyword{sub}(1:end),'_pre.mat'],'EEG');
%将文件保存为Mat格式
end
   