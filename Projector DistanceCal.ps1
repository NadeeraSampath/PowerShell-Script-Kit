#Clear-Host
Write-Host "=== Screen Dimension Calculator ===" -ForegroundColor Cyan
Write-Host "" 

$diagonalSize = 0.0
$widthRatio = 0.0
$heightRatio = 0.0
$screenWidthInches = 0.0
$screenHeightInches = 0.0
$screenOrientation = "l"
$throwDistance = 0.0
$throwRatioMin = 0.0

#Get inputs
$screenRatio = Read-Host -Prompt "Enter screen ratio (Ex: 16:9)"
$screenOrientation = Read-Host -Prompt "Enter screen orientation(Default: landscape) (p/l)"
$diagonalSize = Read-Host -Prompt "Enter diagonal screen size (in inches)"

#Validate diagonal size
if (-not ($diagonalSize -as [double])) {
    Write-Host "❌ Invalid diagonal size. Please enter a numeric value." -ForegroundColor Red
    exit
}


#Ratio-based width & height multipliers
switch ($screenRatio) {
    "4:3" {
        $widthRatio  = 0.80000
        $heightRatio = 0.60000
        $aspectRatioFinder = 1.25
    }
    "16:9" {
        $widthRatio  = 0.87158
        $heightRatio = 0.49026
        $aspectRatioFinder = 1.146
    }
    
    "16:10" {
        $widthRatio  = 0.848
        $heightRatio = 0.530
        $aspectRatioFinder = 1.17924
    }
    "20:9" {
        $widthRatio  = 0.9113
        $heightRatio = 0.4104
        $aspectRatioFinder = 1.09658
    }
    "21:9" {
        $widthRatio  = 0.91915
        $heightRatio = 0.39392
        $aspectRatioFinder = 1.08800
    }
    default {
        Write-Host "Unsupported ratio. Supports for only 4:3, 16:9, 16:10, 21:9 ratios." -ForegroundColor Red
        exit
    }
}

#Calculate dimensions in inches
$screenWidthInches = $widthRatio * $diagonalSize
$screenHeightInches = $heightRatio * $diagonalSize

#Screen Orientation Setting
switch ($screenOrientation) {
    "p" {
        $screenWidthInches, $screenHeightInches = $screenHeightInches, $screenWidthInches
    }
    default {
    }
}

# --- Display results ---
Write-Host ""
Write-Host "📐 Screen Ratio : $screenRatio"
Write-Host "📏 Diagonal     : $diagonalSize inches"
Write-Host "➡️  Width  : $screenWidthInches" -ForegroundColor Green
Write-Host "⬆️  Height : $screenHeightInches" -ForegroundColor Green
Write-Host ""



#$$\text{Throw Distance (TD)} = \text{Throw Ratio (TR)} \times \text{Image Width (W)}$$
Write-Host "=== Projector Throw Ratio, Throw Distance and Screen Calculator ===" -ForegroundColor Cyan
Write-Host "" 

$ProjectionCalNeed = Read-Host -Prompt  "Need to calculate THROW DISTANCE or SCREEN SIZE or THROW RATIO (td/ss/tr)"

switch ($ProjectionCalNeed) {
    "tr" {
        $throwRatioMin = [double]0.00
        $throwDistance = [double](Read-Host -Prompt  "Enter Throw Distance (TD) you need in meters")
        #Convert Screen Width into meters
        $screenWidthMeters = $screenWidthInches * 0.0254
        #Calculate Trow ratio
        $throwRatioMin = $throwDistance / $screenWidthMeters
        $throwRatioMin = [math]::Round($throwRatioMin, 2)
        # --- Display results ---
        Write-Host "" 
        Write-Host "Throw Ratio: $throwRatioMin" -ForegroundColor Green
        Write-Host "" 
    }

    "td" {
        $throwRatioMin = [double](Read-Host -Prompt  "Enter minimum Throw Ratio(TR) of the Projector")
        #Validate throw Ratio
        if (-not ($throwRatioMin -as [double])) {
            Write-Host "❌ Invalid Throw Ratio. Please enter a numeric value." -ForegroundColor Red
            exit
        }
        $throwDistance = $throwRatioMin * $screenWidthInches
        #Convert into meters
        $throwDistance = $throwDistance * 0.0254
        $throwDistance = [math]::Round($throwDistance, 2)
        # --- Display results ---
        Write-Host "" 
        Write-Host "Throw Distance: $throwDistance m" -ForegroundColor Green
        Write-Host "" 
    }

    "ss"{
        $throwRatioMin = [double](Read-Host -Prompt  "Enter minimum Throw Ratio(TR) of the Projector")
        #Validate throw Ratio
        if (-not ($throwRatioMin -as [double])) {
            Write-Host "❌ Invalid Throw Ratio. Please enter a numeric value." -ForegroundColor Red
            exit
        }
        $throwDistance = Read-Host -Prompt  "Enter Throw Distance(TR) to the screen in meters(m)"
        $imageWidth = $throwDistance / $throwRatioMin
        $screenDiagonal = $imageWidth * $aspectRatioFinder
        $imageWidthInches = $imageWidth * 39.3701
        $screenDiagonalInches = $screenDiagonal * 39.3701
        $imageWidthInches = [math]::Round($imageWidthInches, 2)
        $screenDiagonalInches = [math]::Round($screenDiagonalInches, 2)
        $screenDiagonalQuotient = [int]($screenDiagonalInches / 12)
        $screenDiagonalRemainder = $screenDiagonalInches % 12
        # --- Display results ---
        Write-Host ""
        Write-Host "Sreen width : $imageWidthInches inches" -ForegroundColor Green
        Write-Host "Screen Diagonal Size is $screenDiagonalInches ($screenDiagonalQuotient Feets $screenDiagonalRemainder Inches)" -ForegroundColor Green
        Write-Host ""
    }

    default {
        Write-Host "Invalid Input!"
        exit
        
    }
}

