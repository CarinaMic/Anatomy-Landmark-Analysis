% Select landmark area
%
% Input:    pelvisNum:     Number/index of pelvis
%           landmark:      Name of landmark region
%           curve:         Curvature type
%           area:          Struct with closed landmark areas
%           curveStruct:   Struct with extracted curvature data
%           roi:           Struct with ROI data
%
% Output:   area: Struct with selected landmark area:
%                       - sizeAreaVertices
%                       - selectedAreaIdx
%                       - meanCurveSelectedAreas
%                       - selectedComponent
%                       - selectionVertices
%                       - selectedFacesIdx
%                       - selectedFaces

function area = selectArea(pelvisNum, landmark, curve, area, curveStruct, roi)

% Get closed areas
closedVertices = area.(curve).closedVertices;
closedFacesIdx = area.(curve).closedFacesIdx;
closedFaces = area.(curve).closedFaces;
nAreas = numel(closedVertices);
if nAreas == 0
    warning('No closed areas found: pelvis %d, landmark %s', pelvisNum, landmark);
    return;
end

% Calculate area size criterion: number of vertices per connected area (mesh with equal edge length)
sizeArea = zeros(1, nAreas);
for a = 1:nAreas
    sizeArea(1, a) = numel(closedVertices{1, a});
end
maxSizeArea = max(sizeArea);
rangeSizeArea = round(0.7 * maxSizeArea);
selectedAreaIdx = find(sizeArea >= rangeSizeArea);

% Calculate mean curvature for selected areas
meanCurve = zeros(1, numel(selectedAreaIdx));
for a = 1:numel(selectedAreaIdx)
    areaIdx = selectedAreaIdx(a);

    % Vertex-based curvature
    if isfield(curveStruct.(curve), 'vertex')
        curveValuesROI = curveStruct.(curve).vertex(:);
        roiVerticesIdx = roi.verticesROIidx(:);
        areaVertices = closedVertices{1, areaIdx};
        [isInROI, localVertexIdx] = ismember(areaVertices, roiVerticesIdx);
        localVertexIdx = localVertexIdx(isInROI);

        if isempty(localVertexIdx)
            meanCurve(1, a) = NaN;
        else
            meanCurve(1, a) = mean(curveValuesROI(localVertexIdx), 'omitnan');
        end

    % Face-based curvature
    elseif isfield(curveStruct.(curve), 'face')
        curveValuesFaceROI = curveStruct.(curve).face(:);
        roiFacesIdx = roi.facesROIidx(:);
        areaFacesIdx = closedFacesIdx{1, areaIdx};
        [isInROI, localFaceIdx] = ismember(areaFacesIdx, roiFacesIdx);
        localFaceIdx = localFaceIdx(isInROI);

        if isempty(localFaceIdx)
            meanCurve(1, a) = NaN;
        else
            meanCurve(1, a) = mean(curveValuesFaceROI(localFaceIdx), 'omitnan');
        end

    else
        error('No vertex or face curvature found for curveType "%s".', curve);
    end
end

% Select area with maximum mean curvature
[~, bestLocalIdx] = max(meanCurve);
selectedComponent = selectedAreaIdx(bestLocalIdx);
selectionVertices = closedVertices{1, selectedComponent};
selectedFacesIdx = closedFacesIdx{1, selectedComponent};
selectedFaces = closedFaces{1, selectedComponent};

% Store results
area.(curve).sizeAreaVertices = sizeArea;
area.(curve).selectedAreaIdx = selectedAreaIdx;
area.(curve).meanCurveSelectedAreas = meanCurve;
area.(curve).selectedComponent = selectedComponent;
area.(curve).selectionVertices = selectionVertices;
area.(curve).selectedFacesIdx = selectedFacesIdx;
area.(curve).selectedFaces = selectedFaces;

disp(['landmark area selected: pelvis ', num2str(pelvisNum), ', landmark: ', char(landmark)])

end