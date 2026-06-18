% Specify landmark area (cuboid)
%
% Input:    pelvisNum:   Number/index of pelvis
%           landmark:    Name of landmark region
%           stlData:     STL triangulation data
%                       - ConnectivityList: faces
%                       - Points: vertices / point coordinates
%
% Output:   roi: Struct with landmark region of interest:
%                       - position: cuboid position [x y z width height depth]
%                       - verticesROI: logical vector indicating vertices inside ROI
%
% Developed by C.Micheler,
% Department of Orthopaedics and Sports Orthopaedics, TUM School of Medicine and Health, Klinikum rechts der Isar, Technical University of Munich
% Institute for Machine Tools and Industrial Management, TUM School of Engineering and Design, Technical University of Munich

function roi = cuboidROI(pelvisNum, landmark, stlData)

fig = figure;
daspect([1 1 1]); % Axis ratio

patch('Faces', stlData.ConnectivityList, ...
    'Vertices', stlData.Points, ...
    'FaceColor', [0.9 0.75 0.68], ...   % Face color
    'FaceAlpha', 1, ...                  % Transparency of the faces
    'EdgeColor', 'none', ...             % Edge color
    'EdgeAlpha', 0.25, ...               % Transparency of the edges
    'FaceLighting', 'gouraud', ...       % Lighting algorithm
    'AmbientStrength', 0.5);

light('Position', [1 1 5], 'Style', 'infinite');
grid minor
view(3); % Incl. rotate3d with the mouse
title(landmark);

xl = xlim; % x-axis limits
yl = ylim; % y-axis limits
zl = zlim; % z-axis limits

xl_mid = sum(xl) / 2;
yl_mid = sum(yl) / 2;
zl_mid = sum(zl) / 2;

axisAdd = 40;
axis([xl(1)-axisAdd xl(2)+axisAdd ...
    yl(1)-axisAdd yl(2)+axisAdd ...
    zl(1)-axisAdd zl(2)+axisAdd]);

% Interactive cuboid ROI
cub = drawcuboid('Color', [0 0 1], ...
    'Deletable', false, ...
    'EdgeAlpha', 0.8, ...
    'FaceAlpha', 0.25, ...
    'FaceColorOnHover', 'g', ...
    'InteractionsAllowed', 'translate', ...
    'Position', [xl_mid, yl_mid, zl_mid, 40, 40, 40], ...
    'ScrollWheelDuringDraw', 'none');

hold on

% Determine vertices in ROI
vertices_ROI = inROI(cub, ...
    stlData.Points(:,1), ...
    stlData.Points(:,2), ...
    stlData.Points(:,3));

% Plot vertices in ROI
points = scatter3( ...
    stlData.Points(vertices_ROI,1), ...
    stlData.Points(vertices_ROI,2), ...
    stlData.Points(vertices_ROI,3), ...
    5, 'r', 'filled', ...
    'MarkerFaceAlpha', 0.07, ...
    'MarkerEdgeAlpha', 0.07);

% Confirm button
confirmButton = uicontrol( ...
    'Parent', fig, ...
    'Style', 'togglebutton', ...
    'String', 'CONFIRM', ...
    'FontWeight', 'bold', ...
    'Units', 'Pixels', ...
    'Position', [18 20 100 22]);

while confirmButton.Value == 0

    % Determine vertices in ROI after positioning
    vertices_ROI = inROI(cub, ...
        stlData.Points(:,1), ...
        stlData.Points(:,2), ...
        stlData.Points(:,3));

    % Store current cuboid position
    roi.position = cub.Position;

    % Refresh plot / vertices in ROI
    set(points, ...
        'XData', stlData.Points(vertices_ROI,1), ...
        'YData', stlData.Points(vertices_ROI,2), ...
        'ZData', stlData.Points(vertices_ROI,3));

    drawnow;
    pause(0.1);

end

% Store final ROI
roi.position = cub.Position;
roi.verticesROI = vertices_ROI; % logical

% Close plot
close(fig)

disp(['landmark region defined: pelvis ', num2str(pelvisNum), ...
    ', landmark: ', landmark])

end