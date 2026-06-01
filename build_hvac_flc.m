%% 1. Create the Mamdani fuzzy inference system
fis = mamfis('Name','HVAC_Controller', ...
    'AndMethod','min', ...      % rule AND  -> minimum
    'OrMethod','max', ...       % rule OR   -> maximum
    'ImplicationMethod','min', ...   % rule implication
    'AggregationMethod','max', ...   % combine rule outputs
    'DefuzzificationMethod','centroid');

%% 2. INPUT 1 - Temperature (0 to 40 degrees C), 3 fuzzy sets
fis = addInput(fis,[0 40],'Name','Temperature');
fis = addMF(fis,'Temperature','trimf',[0  0  20],'Name','Cold');
fis = addMF(fis,'Temperature','trimf',[15 22.5 30],'Name','Comfortable');
fis = addMF(fis,'Temperature','trimf',[20 40 40],'Name','Hot');

%% 3. INPUT 2 - Humidity (0 to 100 %), 3 fuzzy sets
fis = addInput(fis,[0 100],'Name','Humidity');
fis = addMF(fis,'Humidity','trimf',[0  0  50],'Name','Low');
fis = addMF(fis,'Humidity','trimf',[20 50 80],'Name','Medium');
fis = addMF(fis,'Humidity','trimf',[50 100 100],'Name','High');

%% 4. OUTPUT - HVAC power (-100 to +100), 5 fuzzy sets
%  Negative = cooling, positive = heating
fis = addOutput(fis,[-100 100],'Name','HVAC');
fis = addMF(fis,'HVAC','trimf',[-100 -100 -50],'Name','CoolHigh');
fis = addMF(fis,'HVAC','trimf',[-100  -50   0],'Name','CoolLow');
fis = addMF(fis,'HVAC','trimf',[ -50    0  50],'Name','Off');
fis = addMF(fis,'HVAC','trimf',[   0   50 100],'Name','HeatLow');
fis = addMF(fis,'HVAC','trimf',[  50  100 100],'Name','HeatHigh');

%% 5. RULE BASE - 9 rules (3 temperature x 3 humidity)
%  Columns: [Temperature  Humidity  HVAC  weight  connective(1=AND)]
ruleList = [ ...
    1 1 4 1 1; ...  % Cold        & Low    -> HeatLow
    1 2 4 1 1; ...  % Cold        & Medium -> HeatLow
    1 3 5 1 1; ...  % Cold        & High   -> HeatHigh
    2 1 3 1 1; ...  % Comfortable & Low    -> Off
    2 2 3 1 1; ...  % Comfortable & Medium -> Off
    2 3 2 1 1; ...  % Comfortable & High   -> CoolLow
    3 1 2 1 1; ...  % Hot         & Low    -> CoolLow
    3 2 1 1 1; ...  % Hot         & Medium -> CoolHigh
    3 3 1 1 1];     % Hot         & High   -> CoolHigh
fis = addRule(fis,ruleList);

%% 6. Save the FIS so you can re-open it in the Fuzzy Logic Designer
writeFIS(fis,'HVAC_Controller');   % creates HVAC_Controller.fis
disp('FLC built and saved as HVAC_Controller.fis');

%% 7. Quick functional test - evaluate one operational scenario
%  Hot (32 C) and Humid (75 %) afternoon -> expect strong cooling (negative)
testInput = [32 75];
out = evalfis(fis,testInput);
fprintf('Scenario: Temp=%d C, Humidity=%d %% -> HVAC = %.2f\n', ...
    testInput(1), testInput(2), out);

%% 8. Generate the figures you need for the report
% (a) Membership-function plots
figure('Name','Membership Functions');
subplot(3,1,1); plotmf(fis,'input',1);  title('Temperature');
subplot(3,1,2); plotmf(fis,'input',2);  title('Humidity');
subplot(3,1,3); plotmf(fis,'output',1); title('HVAC');

% (b) Control surface (the key Part-1 deliverable)
figure('Name','Control Surface');
gensurf(fis);
title('HVAC control surface: output vs Temperature and Humidity');
xlabel('Temperature (C)'); ylabel('Humidity (%)'); zlabel('HVAC power');