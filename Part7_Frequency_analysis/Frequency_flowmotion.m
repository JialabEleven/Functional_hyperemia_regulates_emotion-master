clc
clear all

filename = 'raw_data.xlsx';
data = xlsread(filename);

time = data(:,1); % 第一列是时间
savepath = 'deal_before\';
if ~exist(savepath, 'dir')
    mkdir(savepath);
end

% 初始化存储原始频谱数据的变量
all_original_spectrum = [];
all_frequencies = [];

for i = 1:(size(data,2)-1)
    amplitude = data(:, i+1);   % 第 i 个通道
    
    % 原始时域图（如果不需要画，可以注释掉）
    figure();
    plot(time, amplitude);
    title(['原始时域信号 - 通道 ', num2str(i)]);
    xlabel('Time (s)');
    ylabel('Amplitude');
    saveas(gca, [savepath, 'time_raw_', num2str(i), '.tif']);

    % 去均值
    response = amplitude;
    original_mean = mean(response);
    response = response - original_mean;

    % 添加零填充来减少边界效应
    zero_pad = 500;
    response_padded = [zeros(zero_pad,1); response; zeros(zero_pad,1)];

    % FFT
    y = fft(response_padded);

    % 定义采样特性
    sampleNumber = length(response);     % 样本数量（你原程序就是用 response 的长度）
    dt = mean(diff(time));              % 采样间隔
    sampleFrequency = 1/dt;             % 采样频率

    % 计算频率轴（和你原来保持一致）
    delta_f = sampleFrequency / sampleNumber;                   % 频率分辨率
    f = (-sampleNumber/2 : sampleNumber/2-1) * delta_f;         % 频率轴

    % 只取正频部分的幅度谱（保持你原来的方式）
    X_original = fftshift(abs(fft(response)))/sampleNumber;
    original_spectrum = X_original(sampleNumber/2+2:end);       % 略过 DC 后一位
    frequencies = f(sampleNumber/2+2:end);                      % 对应的频率

    % 保存频率和对应的原始频谱值
    if i == 1
        % 记录频率（只在第一次循环里记一次）
        all_frequencies = frequencies;
    end
    all_original_spectrum = [all_original_spectrum, original_spectrum];

    % 为了画图方便，前面加一个 0
    frequency_add = [0, frequencies];
    original_spectrum_add = [0, original_spectrum'];

    % 原始频谱图绘制
    figure();
    plot(frequency_add, original_spectrum_add);
    xlim([0 10]); % 限制横坐标 0–10 Hz（可按需要改）
    title(['原始频谱图 - 通道 ', num2str(i)]);
    xlabel('Frequency (Hz)');
    ylabel('Amplitude');
    saveas(gca, [savepath, 'original_spectrum_', num2str(i), '.tif']);
end

%% === 只保存“原始频谱”到 Excel ===

% 将频率变化和原始频谱数据存储到新的 Excel 文件中
% 行：不同频率点
% 列：Frequency + 每个通道的幅度谱
output_frequency_data_raw = [all_frequencies', all_original_spectrum];

% 生成列名称，第一列为频率，后面 raw_1, raw_2, ...
n = size(all_original_spectrum, 2);
column_names1 = {'Frequency'};
for jj = 1:n
    column_names1{end+1} = ['raw_' num2str(jj)];
end

% 创建表格并保存
output_table_frequency_raw = array2table(output_frequency_data_raw, 'VariableNames', column_names1);

new_filename = 'original_spectrum_data.xlsx'; % 新的 Excel 文件名
fullpath_new = fullfile(savepath, new_filename);
writetable(output_table_frequency_raw, fullpath_new, 'Sheet', 'OriginalSpectrum');
