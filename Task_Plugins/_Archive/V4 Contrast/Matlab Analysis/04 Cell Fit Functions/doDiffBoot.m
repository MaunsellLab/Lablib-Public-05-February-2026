function diffResults = doDiffBoot(reps, v1, v2)

diffResults = zeros(reps, size(v1,2));

length = size(v1,1);
for index = 1:reps
    diffResults(index, :) = v1(ceil(rand() * length), :) - v2(ceil(rand() * length), :);
end

