Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
. (Join-Path $PSScriptRoot 'Busqueda.ps1')
[xml]$markup = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Interfaz.xaml'))
$reader = New-Object Xml.XmlNodeReader $markup
$window = [Windows.Markup.XamlReader]::Load($reader)
$reader.Close()
$workArea = [Windows.SystemParameters]::WorkArea
$window.Width = [Math]::Min($window.Width, $workArea.Width)
$window.Height = [Math]::Min($window.Height, $workArea.Height)
$iconPath=Join-Path $PSScriptRoot 'Panel Admin CodiObertIT.ico'
if (Test-Path -LiteralPath $iconPath) { $window.Icon=[Windows.Media.Imaging.BitmapFrame]::Create([Uri]$iconPath) }
foreach ($controlName in @('navigation','search','searchHint','admin','scan','category','list','baseCount','detectedCount','favoriteCount','machineName','sectionTitle','emptyState','resultsSummary','detailIcon','detailName','detailDescription','detailCommand','permissionHint','open','favorite','loadCustom','customFile','customArgs','browse','runCustom','saveCustom','includePath','portable','export','status','languagePicker','manualButton')) {
    Set-Variable -Name $controlName -Value $window.FindName($controlName) -Scope Script
}
$admin.IsChecked=$savedAdmin
$customFileHint=$window.FindName('customFileHint'); $customArgsHint=$window.FindName('customArgsHint')
$customFile.Add_TextChanged({ $customFileHint.Visibility=if ($customFile.Text) { 'Collapsed' } else { 'Visible' } })
$customArgs.Add_TextChanged({ $customArgsHint.Visibility=if ($customArgs.Text) { 'Collapsed' } else { 'Visible' } })
$baseCount.Text=[string]$baseItems.Count
$machineName.Text=$env:COMPUTERNAME
$globalSearch=$window.FindName('globalSearch'); $resetFilters=$window.FindName('resetFilters'); $viewMode=$window.FindName('viewMode'); $clearSearch=$window.FindName('clearSearch')
$languageCodes=@('es','en')
$languagePicker.ItemsSource=@('Español','English')
$languagePicker.SelectedIndex=[Array]::IndexOf($languageCodes,$script:panelLanguage)
$statsPanel=$window.FindName('statsPanel')
$navWidth=$window.FindName('navWidth'); $detailWidth=$window.FindName('detailWidth')
$brandWords=$window.FindName('brandWords'); $machinePanel=$window.FindName('machinePanel')
$compactDevice=$window.FindName('compactDevice'); $launcherToggle=$window.FindName('launcherToggle')
$script:previousShortLayout=$null
$window.Add_SizeChanged({
    if ($window.ActualWidth -lt 1050) {
        $navWidth.Width=[Windows.GridLength]::new(72)
        $navigation.Tag='compact'
        $brandWords.Visibility='Collapsed'; $machinePanel.Visibility='Collapsed'; $compactDevice.Visibility='Visible'
    } else {
        $navWidth.Width=[Windows.GridLength]::new(204)
        $navigation.Tag=$null
        $brandWords.Visibility='Visible'; $machinePanel.Visibility='Visible'; $compactDevice.Visibility='Collapsed'
    }
    $detailWidth.Width=if ($window.ActualWidth -lt 930) { [Windows.GridLength]::new(202) } else { [Windows.GridLength]::new(250) }
    $short=$window.ActualHeight -lt 710
    $statsPanel.Visibility=if ($short) { 'Collapsed' } else { 'Visible' }
    if ($script:previousShortLayout -ne $short) {
        $launcherToggle.IsChecked=-not $short
        $script:previousShortLayout=$short
    }
})
$machineIP=$window.FindName('machineIP')
function Update-LocalIP {
    try {
        $addresses=@(foreach ($adapter in [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
            if ($adapter.OperationalStatus -ne [Net.NetworkInformation.OperationalStatus]::Up -or $adapter.NetworkInterfaceType -eq [Net.NetworkInformation.NetworkInterfaceType]::Loopback) { continue }
            $properties=$adapter.GetIPProperties()
            $hasGateway=@($properties.GatewayAddresses | Where-Object { $_.Address.AddressFamily -eq [Net.Sockets.AddressFamily]::InterNetwork -and $_.Address.ToString() -ne '0.0.0.0' }).Count -gt 0
            foreach ($unicast in $properties.UnicastAddresses) {
                if ($unicast.Address.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetwork -or [Net.IPAddress]::IsLoopback($unicast.Address) -or $unicast.Address.ToString() -eq '0.0.0.0') { continue }
                [pscustomobject]@{ IP=$unicast.Address.ToString(); Adapter=$adapter.Name; Priority=$(if ($hasGateway) { 0 } else { 1 }) }
            }
        })
        $addresses=@($addresses | Sort-Object Priority,Adapter,IP)
        $ips=@($addresses.IP | Select-Object -Unique)
        if ($ips.Count) {
            $machineIP.Text='IP: '+(($ips | Select-Object -First 3) -join "`nIP: ")
            if ($ips.Count -gt 3) { $machineIP.Text+="`n"+(Get-PanelText MoreAddresses ($ips.Count-3)) }
            $machineIP.ToolTip=($addresses | ForEach-Object { "$($_.Adapter): $($_.IP)" }) -join "`n"
        } else { $machineIP.Text=(Get-PanelText NoIPv4); $machineIP.ToolTip=(Get-PanelText NoIPv4Hint) }
    } catch { $machineIP.Text=(Get-PanelText IpUnavailable); $machineIP.ToolTip=(Get-PanelText NetworkUnavailable) }
}
Update-LocalIP
$ipTimer=New-Object Windows.Threading.DispatcherTimer
$ipTimer.Interval=[TimeSpan]::FromSeconds(30)
$ipTimer.Add_Tick({ Update-LocalIP })
$ipTimer.Start()
$script:navKey='all'
$script:filteredItems=@()
$script:updatingFilters=$false
$glyphs=@{ Sistema=0xE713; Administración=0xE90F; Red=0xE839; Discos=0xEDA2; Diagnóstico=0xE9D9; Aplicaciones=0xE71D; Seguridad=0xEA18; Terminales=0xE756; Periféricos=0xE772; Configuración=0xE115; Carpetas=0xE8B7 }
function Get-Icon([string]$name) {
    if ($glyphs.ContainsKey($name)) { return [string][char]$glyphs[$name] }
    return [string][char]0xE71D
}
function Set-NavigationLabels {
    $navItems=@(
        [pscustomobject]@{Label=(Get-PanelText AllTools); Key='all'; Icon=[string][char]0xE80F},
        [pscustomobject]@{Label=(Get-PanelText Favorites); Key='favorites'; Icon=[string][char]0xE734},
        [pscustomobject]@{Label=(Get-PanelText Installed); Key='installed'; Icon=[string][char]0xE71D},
        [pscustomobject]@{Label=(Get-PanelText MyShortcuts); Key='custom'; Icon=[string][char]0xE8A5}
    )
    foreach ($name in ($baseItems.Category | Select-Object -Unique)) {
        $navItems += [pscustomobject]@{Label=(Get-CatalogCategory $name $script:panelLanguage); Key=$name; Icon=(Get-Icon $name)}
    }
    $navigation.SelectedValuePath='Key'
    $navigation.ItemsSource=$navItems
    $navigation.SelectedValue=$script:navKey
}
function Update-Detail {
    $entry=$list.SelectedItem
    $open.IsEnabled=($null -ne $entry); $favorite.IsEnabled=($null -ne $entry); $loadCustom.IsEnabled=($null -ne $entry)
    if ($null -eq $entry) {
        $detailName.Text=(Get-PanelText SelectTool); $detailDescription.Text=(Get-PanelText SelectDetail); $detailCommand.Text='—'; $favorite.Content=Get-PanelText AddFavorite; return
    }
    $detailName.Text=$entry.DisplayName; $detailDescription.Text=$entry.DisplayDescription
    $detailIcon.Text=$entry.Icon
    $detailCommand.Text=('"'+$entry.File+'" '+$entry.Arguments).Trim()
    $favorite.Content=if ($entry.Name -in $script:favorites) { (Get-PanelText RemoveStar) } else { (Get-PanelText AddStar) }
}
function New-ToolCard($entries, [bool]$builtIn) {
    # Solo el catálogo distribuido usa builtIn. / Only the shipped catalog is trusted as built-in.
    foreach ($entry in $entries) {
        $iconColor = '#365E77'
        $iconBackground = '#E6EEF2'
        switch ($entry.Category) {
            'Red'            { $iconColor='#066B5E'; $iconBackground='#DBF1E9' }
            'Seguridad'      { $iconColor='#875409'; $iconBackground='#FBEDD3' }
            'Administración' { $iconColor='#594A82'; $iconBackground='#EDE8F5' }
            'Discos'         { $iconColor='#84502F'; $iconBackground='#F7EBDD' }
        }
        $labels = Get-CatalogText $entry $builtIn $script:panelLanguage
        [pscustomobject]@{
            DisplayName=$labels.Name; DisplayCategory=$labels.Category; DisplayDescription=$labels.Description
            Name=$entry.Name; Category=$entry.Category; File=$entry.File; Arguments=$entry.Arguments
            Description=$entry.Description; Icon=(Get-Icon $entry.Category); IconColor=$iconColor
            IconBackground=$iconBackground; FavoriteMark=''; BuiltIn=$builtIn
        }
    }
}

function Set-CardWidth {
    if ($viewMode.SelectedIndex -ne 0) {
        $list.ItemContainerStyle=$window.Resources['CardItem']
        $script:lastCardWidth=0
        return
    }
    if ($list.ActualWidth -le 0) { return }
    $availableWidth=[Math]::Max(120,$list.ActualWidth-[Windows.SystemParameters]::VerticalScrollBarWidth-3)
    $columns=[Math]::Max(1,[Math]::Floor($availableWidth/228))
    $width=[Math]::Floor($availableWidth/$columns)-10
    if ($width -eq $script:lastCardWidth) { return }
    $style=New-Object Windows.Style([Windows.Controls.ListBoxItem],$window.Resources['CardItem'])
    [void]$style.Setters.Add((New-Object Windows.Setter([Windows.FrameworkElement]::WidthProperty,[double]$width)))
    $list.ItemContainerStyle=$style
    $script:lastCardWidth=$width
}

function Render-Results {
    $selectedBefore=$list.SelectedItem
    $cards=$script:filteredItems
    $list.ItemsSource=$cards
    $emptyState.Visibility=if ($cards.Count) { 'Collapsed' } else { 'Visible' }
    $resultsSummary.Text=if ($cards.Count -eq 1) { (Get-PanelText ResultSingle) } else { Get-PanelText ResultMany $cards.Count }
    $favoriteCount.Text=[string]@($script:favorites | Select-Object -Unique).Count
    if ($cards.Count) {
        if ($selectedBefore -and $list.Items.Contains($selectedBefore)) { $list.SelectedItem=$selectedBefore }
        else {
            $list.SelectedIndex=0
            if ($selectedBefore) {
                foreach ($card in $cards) {
                    if ($card.BuiltIn -eq $selectedBefore.BuiltIn -and $card.Name -eq $selectedBefore.Name -and
                        $card.Category -eq $selectedBefore.Category -and $card.File -eq $selectedBefore.File -and $card.Arguments -eq $selectedBefore.Arguments) {
                        $list.SelectedItem=$card; break
                    }
                }
            }
        }
        $list.ScrollIntoView($list.SelectedItem)
    }
    Update-Detail
    $status.Text=(Get-PanelText ListHint)
}
function Refresh-List {
    if ($script:updatingFilters) { return }
    $query=$search.Text.Trim()
    $isGlobal=$query -and $globalSearch.IsChecked
    $sectionTitle.Text=if ($isGlobal) { (Get-PanelText GlobalResults) } elseif ($navigation.SelectedItem) { $navigation.SelectedItem.Label } else { (Get-PanelText AllTools) }
    $searchHint.Visibility=if ($query) { 'Collapsed' } else { 'Visible' }
    $selectedCategory=if ($category.SelectedIndex -gt 0) { $script:categoryKeys[$category.SelectedIndex] } else { '' }
    if ($script:cachedQuery -cne $query -or $null -eq $script:queryMatches) {
        if ($query) { $script:queryMatches = @(Find-Tools $script:searchIndex $query) }
        else { $script:queryMatches = $script:allCards }
        $script:cachedQuery = $query
    }
    if ($isGlobal -or ($script:navKey -eq 'all' -and $category.SelectedIndex -le 0)) {
        $script:filteredItems = $script:queryMatches
    } else {
        $script:filteredItems=@(foreach ($entry in $script:queryMatches) {
            if ($selectedCategory -and $entry.Category -ne $selectedCategory) { continue }
            if ($script:navKey -eq 'favorites' -and $entry.Name -notin $script:favorites) { continue }
            if ($script:navKey -eq 'installed' -and $entry.Category -notlike 'Apps *' -and $entry.Category -ne 'Ejecutables PATH') { continue }
            if ($script:navKey -eq 'custom' -and $entry.Category -notin @('Personalizados','Apps portables')) { continue }
            if ($script:navKey -notin @('all','favorites','installed','custom') -and $entry.Category -ne $script:navKey) { continue }
            $entry
        })
    }
    Render-Results
}

function Set-CardFavorites {
    $names=@{}
    foreach ($name in $script:favorites) { $names[$name]=$true }
    foreach ($card in $script:allCards) {
        $card.FavoriteMark=if ($names.ContainsKey($card.Name)) { '★' } else { '' }
    }
    $script:indexedFavoriteNames=$names
}

function Set-CatalogItems {
    $script:items=@($baseItems)+@($script:customItems)+$script:detectedItems
    $customIndex=@(New-SearchIndex @(New-ToolCard $script:customItems $false))
    $script:indexedCustomItems=$script:customItems
    $script:searchIndex=$script:baseIndex+$customIndex+$script:detectedIndex
    $script:allCards=@(foreach ($record in $script:searchIndex) { $record.Entry })
    Set-CardFavorites
    $script:queryMatches=$null
    $script:updatingFilters=$true
    try { Set-CategoryLabels } finally { $script:updatingFilters=$false }
    $detectedCount.Text=[string]$script:detectedItems.Count
    Refresh-List
}

function Set-CategoryLabels {
    $previous=if ($category.SelectedIndex -gt 0) { $script:categoryKeys[$category.SelectedIndex] } else { '' }
    $script:categoryKeys=@('') + @($script:items.Category | Select-Object -Unique)
    $category.ItemsSource=@(foreach ($key in $script:categoryKeys) {
        if ($key) { Get-CatalogCategory $key $script:panelLanguage } else { Get-PanelText AllCategories }
    })
    $category.SelectedIndex=[Math]::Max(0,[Array]::IndexOf($script:categoryKeys,$previous))
}

function Sync-CatalogPreferences {
    # Un guardado puede recuperar los accesos de otra ventana, incluso si solo se cambió una casilla.
    # Saving can merge another window’s shortcuts, even when only a checkbox changed.
    if ($script:customItems.Count -ne $script:indexedCustomItems.Count) { Set-CatalogItems; return }
    for ($i=0; $i -lt $script:customItems.Count; $i++) {
        $current=$script:customItems[$i]
        $before=$script:indexedCustomItems[$i]
        if ($current.Name -cne $before.Name -or $current.Category -cne $before.Category -or
            $current.File -cne $before.File -or $current.Arguments -cne $before.Arguments -or
            $current.Description -cne $before.Description) { Set-CatalogItems; return }
    }
    if ($script:favorites.Count -eq $script:indexedFavoriteNames.Count) {
        $same=$true
        foreach ($name in $script:favorites) {
            if (!$script:indexedFavoriteNames.ContainsKey($name)) { $same=$false; break }
        }
        if ($same) { return }
    }
    Set-CardFavorites
    $list.Items.Refresh()
    Refresh-List
}

function Detect-Applications {
    Update-LocalIP
    $scan.IsEnabled=$false; $window.Cursor=[Windows.Input.Cursors]::Wait
    $status.Text=(Get-PanelText Scanning)
    try {
        $detected=@(Get-DetectedApplications -IncludePath:$includePath.IsChecked)
        $newIndex=@(New-SearchIndex @(New-ToolCard $detected $false))
        $script:detectedItems=$detected
        $script:detectedIndex=$newIndex
        Set-CatalogItems
        if ($script:preferencesReadOnly) { $status.Text=(Get-PanelText ReadOnlyProfile) }
    } catch { $status.Text=Get-PanelText ScanError $_.Exception.Message }
    finally { $script:updatingFilters=$false; $scan.IsEnabled=$true; $window.Cursor=$null }
}
function Launch-Selected([bool]$Elevate = [bool]$admin.IsChecked) {
    $selected = $list.SelectedItem
    if ($selected) { Launch-Tool $selected.File $selected.Arguments -Elevate $Elevate -BuiltIn ([bool]$selected.BuiltIn) }
}
function Toggle-Favorite {
    if (-not $list.SelectedItem) { return }
    $name=$list.SelectedItem.Name
    if ($name -in $script:favorites) { $script:favorites=@($script:favorites | Where-Object { $_ -ne $name }) } else { $script:favorites+= $name }
    if (-not (Save-Preferences)) { return }
    Sync-CatalogPreferences
}
function Load-Custom {
    if ($list.SelectedItem) {
        $launcherToggle.IsChecked=$true
        $customFile.Text=$list.SelectedItem.File; $customArgs.Text=$list.SelectedItem.Arguments
        [void]$customArgs.Focus()
    }
}
$navigation.Add_SelectionChanged({
    if ($navigation.SelectedItem -and -not $script:updatingFilters) {
        $script:navKey=$navigation.SelectedItem.Key; $sectionTitle.Text=$navigation.SelectedItem.Label
        $script:updatingFilters=$true; $category.SelectedIndex=0; $script:updatingFilters=$false; Refresh-List
    }
})
$search.Add_TextChanged({ Refresh-List })
$globalSearch.Add_Checked({ Refresh-List }); $globalSearch.Add_Unchecked({ Refresh-List })
$clearSearch.Add_Click({ $search.Clear(); [void]$search.Focus() })
$resetFilters.Add_Click({ $script:updatingFilters=$true; $search.Clear(); $navigation.SelectedIndex=0; $script:navKey='all'; $category.SelectedIndex=0; $script:updatingFilters=$false; Refresh-List })
$viewMode.Add_SelectionChanged({
    if ($viewMode.SelectedIndex -eq 1) { $list.ItemTemplate=$window.Resources['ToolCompact']; $list.ItemsPanel=$window.Resources['CompactPanel'] }
    else { $list.ItemTemplate=$window.Resources['ToolCards']; $list.ItemsPanel=$window.Resources['CardsPanel'] }
    Set-CardWidth
    if ($list.SelectedItem) { $list.ScrollIntoView($list.SelectedItem) }
})
$resizeTimer=New-Object Windows.Threading.DispatcherTimer; $resizeTimer.Interval=[TimeSpan]::FromMilliseconds(180)
$resizeTimer.Add_Tick({ $resizeTimer.Stop(); Set-CardWidth })
$list.Add_SizeChanged({ if ($viewMode.SelectedIndex -eq 0) { $resizeTimer.Stop(); $resizeTimer.Start() } })
$search.Add_PreviewKeyDown({
    if ($_.Key -eq 'Escape') { $search.Clear(); $_.Handled=$true }
    elseif ($_.Key -eq 'Down') { [void]$list.Focus(); $_.Handled=$true }
    elseif ($_.Key -eq 'Return') { Launch-Selected; $_.Handled=$true }
})
$category.Add_SelectionChanged({ Refresh-List })
$list.Add_SelectionChanged({ Update-Detail })
$list.Add_MouseDoubleClick({
    $node=$_.OriginalSource
    while ($node -and $node -isnot [Windows.Controls.ListBoxItem]) {
        if ($node -is [Windows.Media.Visual] -or $node -is [Windows.Media.Media3D.Visual3D]) { $node=[Windows.Media.VisualTreeHelper]::GetParent($node) } else { $node=$null }
    }
    if ($node) { $node.IsSelected=$true; Launch-Selected }
})
$list.Add_KeyDown({ if ($_.Key -eq 'Return') { Launch-Selected; $_.Handled=$true } })
$window.Add_PreviewKeyDown({ if ($_.Key -eq 'F' -and ([Windows.Input.Keyboard]::Modifiers -band [Windows.Input.ModifierKeys]::Control)) { [void]$search.Focus(); $search.SelectAll(); $_.Handled=$true } })
$scan.Add_Click({ Detect-Applications })
$includePath.Add_Checked({ Detect-Applications }); $includePath.Add_Unchecked({ Detect-Applications })
$admin.Add_Checked({ $permissionHint.Text=(Get-PanelText AdminPermissions); if (Save-Preferences) { Sync-CatalogPreferences } })
$admin.Add_Unchecked({ $permissionHint.Text=(Get-PanelText NormalPermissions); if (Save-Preferences) { Sync-CatalogPreferences } })

$open.Add_Click({ Launch-Selected }); $favorite.Add_Click({ Toggle-Favorite }); $loadCustom.Add_Click({ Load-Custom })
$runCustom.Add_Click({ Launch-Tool $customFile.Text $customArgs.Text -Elevate ([bool]$admin.IsChecked) -BuiltIn $false })
$customArgs.Add_KeyDown({ if ($_.Key -eq 'Return') { Launch-Tool $customFile.Text $customArgs.Text -Elevate ([bool]$admin.IsChecked) -BuiltIn $false; $_.Handled=$true } })
$browse.Add_Click({
    $dialog=New-Object Windows.Forms.OpenFileDialog; $dialog.Filter=(Get-PanelText ProgramsFilter)
    if ($dialog.ShowDialog() -eq 'OK') { $customFile.Text=$dialog.FileName }; $dialog.Dispose()
})
$export.Add_Click({
    $dialog=New-Object Microsoft.Win32.SaveFileDialog; $dialog.Filter=(Get-PanelText CsvFilter); $dialog.FileName=(Get-PanelText CsvFile)
    if ($dialog.ShowDialog($window)) {
        try {
            # Los encabezados CSV son estables. / CSV headers are stable for automation.
            $rows = foreach ($card in $script:allCards) {
                [pscustomobject]@{Name=$card.DisplayName; Category=$card.DisplayCategory; File=$card.File; Arguments=$card.Arguments; Description=$card.DisplayDescription}
            }
            Export-PanelCatalog -Entries $rows -Path $dialog.FileName
            $status.Text=Get-PanelText Exported
        } catch { $status.Text=Get-PanelText ExportError $_.Exception.Message }
    }
})
function New-AccessDialog([string]$initialName) {
    [xml]$dialogMarkup=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Guardar-acceso.xaml'))
    $dialogReader=New-Object Xml.XmlNodeReader $dialogMarkup
    $saveDialog=[Windows.Markup.XamlReader]::Load($dialogReader); $dialogReader.Close()
    $saveDialog.Resources.MergedDictionaries.Add($window.Resources)
    $saveDialog.Language=$window.Language
    $saveDialog.Owner=$window
    $nameTextBox=$saveDialog.FindName('nameTextBox'); $nameTextBox.Text=$initialName
    $validationText=$saveDialog.FindName('validationText')
    $saveDialog.FindName('confirmSave').Add_Click({
        if (-not $nameTextBox.Text.Trim()) { $validationText.Visibility='Visible'; [void]$nameTextBox.Focus(); return }
        $saveDialog.DialogResult=$true
    }.GetNewClosure())
    $nameTextBox.Add_TextChanged({ $validationText.Visibility='Collapsed' }.GetNewClosure())
    $saveDialog.Add_ContentRendered({ [void]$nameTextBox.Focus(); $nameTextBox.SelectAll() }.GetNewClosure())
    return $saveDialog
}
$saveCustom.Add_Click({
    if (-not $customFile.Text.Trim()) { $status.Text=(Get-PanelText EnterTarget); [void]$customFile.Focus(); return }
    try { $initialName=[IO.Path]::GetFileNameWithoutExtension($customFile.Text) } catch { $initialName=(Get-PanelText MyShortcut) }
    $saveDialog=New-AccessDialog $initialName
    if ($saveDialog.ShowDialog()) {
        $newEntry=[pscustomobject]@{Name=$saveDialog.FindName('nameTextBox').Text.Trim(); Category='Personalizados'; File=$customFile.Text.Trim(); Arguments=$customArgs.Text; Description='Acceso guardado por el usuario'}
        $script:customItems=@($script:customItems | Where-Object { -not ($_.Name -eq $newEntry.Name -and $_.Category -eq 'Personalizados') })+@($newEntry)
        if (-not (Save-Preferences)) { return }
        Set-CatalogItems
        $status.Text=(Get-PanelText ShortcutSaved)
    }
})
$portable.Add_Click({
    $dialog=New-Object Windows.Forms.FolderBrowserDialog; $dialog.Description=(Get-PanelText SelectFolder); $dialog.ShowNewFolderButton=$false
    if ($dialog.ShowDialog() -eq 'OK') {
        $window.Cursor=[Windows.Input.Cursors]::Wait
        try {
            $existing=@{}
            foreach ($entry in $script:customItems) { $existing[$entry.File]=$true }
            $newItems=@(foreach ($exe in (Get-PanelFolderFiles $dialog.SelectedPath '.exe')) {
                if ($existing.ContainsKey($exe.FullName)) { continue }
                $existing[$exe.FullName]=$true
                [pscustomobject]@{Name=[IO.Path]::GetFileNameWithoutExtension($exe.Name); Category='Apps portables'; File=$exe.FullName; Arguments=''; Description="Aplicación de carpeta: $($exe.DirectoryName)"}
            })
            $count=$newItems.Count
            $script:customItems=@($script:customItems)+$newItems
            if (Save-Preferences) {
                Set-CatalogItems
                $status.Text=Get-PanelText Imported $count
            }
        } catch { $status.Text=Get-PanelText ImportError $_.Exception.Message }
        finally { $window.Cursor=$null }
    }; $dialog.Dispose()
})
$menu=New-Object Windows.Controls.ContextMenu
$menuLabels=@('OpenStandard','OpenAdmin','CopyCommand','LoadLauncher','ToggleFavorite','RemoveShortcut')
foreach ($key in $menuLabels) {
    $menuItem=New-Object Windows.Controls.MenuItem
    [void]$menu.Items.Add($menuItem)
}
$list.ContextMenu=$menu
$menu.Add_Opened({ if (-not $list.SelectedItem) { $menu.IsOpen=$false; return }; $menu.Items[5].IsEnabled=$list.SelectedItem.Category -in @('Personalizados','Apps portables') })
$list.Add_PreviewMouseRightButtonDown({
    $node=$_.OriginalSource
    while ($node -and $node -isnot [Windows.Controls.ListBoxItem]) {
        if ($node -is [Windows.Media.Visual] -or $node -is [Windows.Media.Media3D.Visual3D]) { $node=[Windows.Media.VisualTreeHelper]::GetParent($node) } else { $node=$null }
    }
    if ($node) { $node.IsSelected=$true }
})
$menu.Items[0].Add_Click({ Launch-Selected -Elevate $false })
$menu.Items[1].Add_Click({ Launch-Selected -Elevate $true })
$menu.Items[2].Add_Click({ [Windows.Clipboard]::SetText($detailCommand.Text); $status.Text=(Get-PanelText Copied) })
$menu.Items[3].Add_Click({ Load-Custom }); $menu.Items[4].Add_Click({ Toggle-Favorite })
$menu.Items[5].Add_Click({
    $selected=$list.SelectedItem
    if ($selected.Category -notin @('Personalizados','Apps portables')) { return }
    $script:customItems=@($script:customItems | Where-Object {
        $_.Category -ne $selected.Category -or $_.Name -ne $selected.Name -or
        $_.File -ne $selected.File -or $_.Arguments -ne $selected.Arguments
    })
    if (Save-Preferences) { Set-CatalogItems }
})
function Update-PanelLanguage {
    # Separar claves y etiquetas conserva filtros, selección y favoritos al cambiar de idioma.
    # Stable keys preserve filters, selection and favorites when the display language changes.
    Set-PanelWindowLanguage $window $script:panelLanguage
    $manualButton.Tag=Join-Path $manualFolder ("Manual.{0}.pdf" -f $script:panelLanguage)
    $script:updatingFilters=$true
    try {
        $viewIndex=[Math]::Max(0,$viewMode.SelectedIndex)
        $viewMode.ItemsSource=@((Get-PanelText Cards),(Get-PanelText CompactList))
        $viewMode.SelectedIndex=$viewIndex
        Set-NavigationLabels
        Set-CategoryLabels
        for ($i=0; $i -lt $menuLabels.Count; $i++) { $menu.Items[$i].Header=Get-PanelText $menuLabels[$i] }
        $permissionHint.Text=if ($admin.IsChecked) { Get-PanelText AdminPermissions } else { Get-PanelText NormalPermissions }
        foreach ($card in $script:allCards) {
            $labels=Get-CatalogText $card $card.BuiltIn $script:panelLanguage
            $card.DisplayName=$labels.Name; $card.DisplayCategory=$labels.Category; $card.DisplayDescription=$labels.Description
        }
        $list.Items.Refresh()
    } finally { $script:updatingFilters=$false }
    Update-LocalIP
    Refresh-List
}
$languagePicker.Add_SelectionChanged({
    if ($languagePicker.SelectedIndex -lt 0) { return }
    $choice=$languageCodes[$languagePicker.SelectedIndex]
    if ($choice -notin 'es','en' -or $choice -eq $script:panelLanguage) { return }
    $script:panelLanguage=$choice
    $script:languageChoice=$choice
    Update-PanelLanguage
    if (Save-Preferences) { Sync-CatalogPreferences }
})
$manualFolder=$PSScriptRoot
$manualButton.Add_Click({
    try {
        $pdf=[string]$manualButton.Tag
        if (![IO.File]::Exists($pdf)) { throw [IO.FileNotFoundException]::new() }
        $info=New-Object Diagnostics.ProcessStartInfo
        $info.FileName=$pdf; $info.UseShellExecute=$true
        $viewer=[Diagnostics.Process]::Start($info)
        if ($null -ne $viewer) { $viewer.Dispose() }
    } catch { $status.Text=Get-PanelText ManualError }
})
$script:baseIndex=@(New-SearchIndex @(New-ToolCard $baseItems $true))
$script:detectedIndex=@()
$script:detectedItems=@()
Set-CardWidth
Set-CatalogItems
Update-PanelLanguage
$list.Add_Loaded({ Set-CardWidth })
$window.Add_ContentRendered({ Set-CardWidth; Detect-Applications; [void]$search.Focus() })
$window.Add_Closing({ $ipTimer.Stop(); $resizeTimer.Stop(); Save-Preferences })
[void]$window.ShowDialog()
