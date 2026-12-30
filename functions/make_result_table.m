function results = make_result_table(data_names, method_names, accuracy, t)
% Summarizes the accuracy and t values in a table.
%
% Input
%   data_names   : dataset names (cell array)
%   method_names : method names (cell array)
%   accuracy, t  : arrays of size (methods x splits x datasets)
% Output
%   results      : table with one row per (dataset, method) pair

DataName = {};
Method = {};
A = [];
T = [];
for d = 1:length(data_names)
    for m = 1:length(method_names)
        DataName{end+1, 1} = data_names{d};
        Method{end+1, 1} = method_names{m};
        A(end+1, :) = accuracy(m, :, d);
        T(end+1, :) = t(m, :, d);
    end
end

results = table();
results.DataName = DataName;
results.Method = Method;
results.Split1Accuracy = A(:, 1);
results.Split2Accuracy = A(:, 2);
results.Split3Accuracy = A(:, 3);
results.MeanAccuracy = mean(A, 2);
results.Split1T = T(:, 1);
results.Split2T = T(:, 2);
results.Split3T = T(:, 3);
end
