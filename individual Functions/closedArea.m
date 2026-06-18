% Extract closed areas
%
% Finds faces around top curvature vertices and separates them into connected landmark areas
%
% Input:    pelvisNum:   Number/index of pelvis
%           landmark:    Name of landmark region
%           curve:       Curvature type
%           stlData:     STL triangulation data
%                       - ConnectivityList: faces
%                       - Points: vertices / point coordinates
%           roi:         Struct with ROI data:
%                       - facesROIidx: global face row indices inside ROI
%           curveStruct: Struct with extracted curvature data
%
% Output:   area: Struct with closed landmark areas:
%                       - candidateFacesIdx
%                       - candidateFaces
%                       - candidateVerticesIdx
%                       - faceComponent
%                       - closedVertices
%                       - closedFacesIdx
%                       - closedFaces

function area = closedArea(pelvisNum, landmark, curve, stlData, roi, curveStruct)

facesAll = stlData.ConnectivityList;

% Faces inside ROI
roiFacesIdx = roi.facesROIidx;        % global face row indices
roiFaces = facesAll(roiFacesIdx, :);  % global vertex indices

% Top curvature vertices from extractCurve
if isfield(curveStruct.(curve), 'rangeVertexIdx')
    curveRangeVertices = curveStruct.(curve).rangeVertexIdx(:);
elseif isfield(curveStruct.(curve), 'rangeFaceVertexIdx')
    curveRangeVertices = curveStruct.(curve).rangeFaceVertexIdx(:);
end

% Find faces that belong to the top curvature vertex range
% Face is selected if at least one of its vertices is a top curvature vertex.
candidateFaceLog = any(ismember(roiFaces, curveRangeVertices), 2);
candidateFacesIdx = roiFacesIdx(candidateFaceLog);
candidateFaces = facesAll(candidateFacesIdx, :);
candidateVerticesIdx = unique(candidateFaces(:));

if isempty(candidateFaces)
    warning('No candidate faces found: pelvis %d, landmark %s', pelvisNum, landmark);
    return;
end

% Determine connected areas: faces are connected if they share at least one two
nFaces = size(candidateFaces, 1);
faceComponent = zeros(nFaces, 1);
componentCounter = 0;

for f = 1:nFaces
    % Face already assigned to a component
    if faceComponent(f) ~= 0
        continue;
    end

    componentCounter = componentCounter + 1;

    % Start new component
    stack = f;
    faceComponent(f) = componentCounter;

    while ~isempty(stack)
        currentFace = stack(end);
        stack(end) = [];

        currentVertices = candidateFaces(currentFace, :);

        % Find all faces that share at least two vertex
        connectedLog = sum(ismember(candidateFaces, currentVertices), 2) >= 2;
        %with one shared vertex: connectedLog = any(ismember(candidateFaces, currentVertices), 2);

        % Only faces not assigned yet
        newFaces = find(connectedLog & faceComponent == 0);
        faceComponent(newFaces) = componentCounter;
        stack = [stack; newFaces];
    end
end

closedVertices = cell(1, componentCounter);
closedFacesIdx = cell(1, componentCounter);
closedFaces = cell(1, componentCounter);

for c = 1:componentCounter
    componentFaceLog = faceComponent == c;
    closedFacesIdx{1, c} = candidateFacesIdx(componentFaceLog);
    closedFaces{1, c} = facesAll(closedFacesIdx{1, c}, :);
    closedVertices{1, c} = unique(closedFaces{1, c}(:));
end

% Store
area.(curve).candidateFacesIdx = candidateFacesIdx;
area.(curve).candidateFaces = candidateFaces;
area.(curve).candidateVerticesIdx = candidateVerticesIdx;
area.(curve).faceComponent = faceComponent;
area.(curve).closedVertices = closedVertices;
area.(curve).closedFacesIdx = closedFacesIdx;
area.(curve).closedFaces = closedFaces;

fprintf('landmark closed areas extracted: pelvis %d, landmark: %s, areas: %d\n', ...
    pelvisNum, landmark, componentCounter);

end