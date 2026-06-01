%  STW7085CEM Advanced Machine Learning - Task 2, Part 3
%  Comparison of optimisation techniques on CEC'2005 benchmark functions
%
%  Functions : F1  Shifted Sphere      (unimodal,   f_bias = -450)
%              F6  Shifted Rosenbrock   (multimodal, f_bias = +390)
%  Methods   : Genetic Algorithm (GA)  vs  Particle Swarm Optimisation (PSO)
%  Dimensions: D = 2 and D = 10
%  Runs      : 15 independent runs per (function, method, dimension)
%  Reported  : mean, standard deviation, best, worst   (+ convergence plots)
%
%  Uses the official CEC'2005 code (benchmark_func.m, Liang & Suganthan).
%  The known global-optimum values are F1 -> -450 and F6 -> +390, so the
%  error of a solution is (found value - f_bias).
%  ========================================================================

clc; clear; close all;
global initial_flag

funcs   = [1 6];                 % CEC'2005 function numbers
fnames  = {'F1 Shifted Sphere','F6 Shifted Rosenbrock'};
fbias   = [-450 390];            % known global optima
dims    = [2 10];
nRuns   = 15;
lb_val  = -100;  ub_val = 100;   % search bounds for both functions

results = struct();  row = 0;
summary = {};                    % for the final printed table

for fi = 1:numel(funcs)
  fn = funcs(fi);
  for di = 1:numel(dims)
    D  = dims(di);
    lb = lb_val*ones(1,D);
    ub = ub_val*ones(1,D);

    % Objective wrapper. benchmark_func expects a ROW vector and returns
    % the biased value; we reset initial_flag once per (function,D) block.
    objective = @(x) benchmark_func(x, fn);

    %% ---- GA : 15 runs --------------------------------------------------
    gaBest = zeros(nRuns,1);
    gaCurve = [];                       % store one representative curve
    for r = 1:nRuns
      initial_flag = 0;                 % reset cached shift data
      opts = optimoptions('ga', ...
          'PopulationSize',50, ...
          'MaxGenerations',100, ...
          'Display','off');
      if r==1
          opts = optimoptions(opts,'OutputFcn',@gaRecord);  % capture curve
          clear gaRecord;  global GAHIST; GAHIST=[];
      end
      [~,fval] = ga(objective, D, [],[],[],[], lb, ub, [], opts);
      gaBest(r) = fval - fbias(fi);     % error from known optimum
      if r==1, gaCurve = GAHIST - fbias(fi); end
    end

    %% ---- PSO : 15 runs -------------------------------------------------
    psoBest = zeros(nRuns,1);
    psoCurve = [];
    for r = 1:nRuns
      initial_flag = 0;                 % reset cached shift data
      opts = optimoptions('particleswarm', ...
          'SwarmSize',50, ...
          'MaxIterations',100, ...
          'Display','off');
      if r==1
          opts = optimoptions(opts,'OutputFcn',@psoRecord);
          clear psoRecord; global PSOHIST; PSOHIST=[];
      end
      [~,fval] = particleswarm(objective, D, lb, ub, opts);
      psoBest(r) = fval - fbias(fi);
      if r==1, psoCurve = PSOHIST - fbias(fi); end
    end

    %% ---- collect statistics -------------------------------------------
    row = row + 1;
    summary(row,:) = { fnames{fi}, D, 'GA', ...
        mean(gaBest), std(gaBest), min(gaBest), max(gaBest) }; %#ok<*SAGROW>
    row = row + 1;
    summary(row,:) = { fnames{fi}, D, 'PSO', ...
        mean(psoBest), std(psoBest), min(psoBest), max(psoBest) };

    %% ---- convergence plot for this (function,D) ------------------------
    figure('Name',sprintf('Convergence %s D=%d',fnames{fi},D));
    semilogy(gaCurve,'-','LineWidth',1.5); hold on;
    semilogy(psoCurve,'-','LineWidth',1.5);
    grid on; xlabel('Iteration / Generation'); ylabel('Error (log scale)');
    legend('GA','PSO','Location','best');
    title(sprintf('Convergence on %s (D=%d)',fnames{fi},D));
  end
end

%% ---- print the results table -----------------------------------------
fprintf('\n================ RESULTS (error from known optimum) ================\n');
fprintf('%-22s %3s %5s %12s %12s %12s %12s\n', ...
        'Function','D','Algo','Mean','Std','Best','Worst');
for i = 1:size(summary,1)
  fprintf('%-22s %3d %5s %12.4g %12.4g %12.4g %12.4g\n', ...
      summary{i,1}, summary{i,2}, summary{i,3}, ...
      summary{i,4}, summary{i,5}, summary{i,6}, summary{i,7});
end
fprintf('====================================================================\n');

%% ======================= helper output functions =======================
function [state,opts,changed] = gaRecord(opts,state,flag)
    global GAHIST; changed=false;
    if strcmp(flag,'iter') || strcmp(flag,'init')
        GAHIST(end+1) = min(state.Score);
    end
end

function stop = psoRecord(optimValues,flag)
    global PSOHIST; stop=false;
    if strcmp(flag,'iter') || strcmp(flag,'init')
        PSOHIST(end+1) = optimValues.bestfval;
    end
end