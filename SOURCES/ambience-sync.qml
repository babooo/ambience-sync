import QtQuick 2.0
import Sailfish.Silica 1.0
import Nemo.Configuration 1.0

Page {
    id: page

    readonly property var styleDescriptions: [
        //: Description of the Tonal Spot style, shown under the Theme style combo box
        //% "Default style that uses a balanced color range"
        qsTrId("ambience_sync-de-style_tonal"),
        //: Description of the Vibrant style, shown under the Theme style combo box
        //% "More saturated and colorful version of default style"
        qsTrId("ambience_sync-de-style_vibrant"),
        //: Description of the Rainbow style. Tint means a faint color overlay on backgrounds
        //% "No background tint so colors stand out"
        qsTrId("ambience_sync-de-style_rainbow")
    ]

    // Values are stored in dconf; the root service reads them from there.
    ConfigurationValue {
        id: enabledConf
        key: "/desktop/ambience-sync/enabled"
        defaultValue: false
    }

    ConfigurationValue {
        id: monochromeConf
        key: "/desktop/ambience-sync/monochrome"
        defaultValue: false
    }

    // Stored as an index. The order of the MenuItems below must match the
    // index-to-name mapping in apply.sh.
    ConfigurationValue {
        id: styleConf
        key: "/desktop/ambience-sync/style_index"
        defaultValue: 0
    }

    ConfigurationValue {
        id: followConf
        key: "/desktop/ambience-sync/follow_dark_mode"
        defaultValue: false
    }

    ConfigurationValue {
        id: textConf
        key: "/desktop/ambience-sync/follow_text_size"
        defaultValue: false
    }

    // Written by the root service: false when this Android can't apply colors.
    // Unset counts as supported, so nothing is hidden while it is not known.
    ConfigurationValue {
        id: colorsSupportedConf
        key: "/desktop/ambience-sync/colors_supported"
        defaultValue: true
    }
    readonly property bool colorsSupported: colorsSupportedConf.value !== false

    ConfigurationValue {
        id: pureBlackConf
        key: "/desktop/ambience-sync/pure_black"
        defaultValue: false
    }

    ConfigurationValue {
        id: pureBlackAllConf
        key: "/desktop/ambience-sync/pure_black_all"
        defaultValue: false
    }

    // Set to true to ask the root service to remove the package
    ConfigurationValue {
        id: uninstallConf
        key: "/desktop/ambience-sync/uninstall"
        defaultValue: false
    }

    // The About page lives in this file so the package needs no extra files
    Component {
        id: aboutComponent

        Page {
            SilicaFlickable {
                anchors.fill: parent
                contentHeight: aboutColumn.height + Theme.paddingLarge

                Column {
                    id: aboutColumn
                    width: parent.width
                    spacing: Theme.paddingLarge

                    PageHeader {
                        //: Title of the About page
                        //% "About"
                        title: qsTrId("ambience_sync-he-about")
                    }

                    Repeater {
                        model: [
                            //: About page, paragraph 1
                            //% "ambience-sync is a simple add-on that keeps Android apps in step with your Sailfish ambience. It syncs Android's colors and dark/light mode with the current ambience, and can match Android's text size to Sailfish's."
                            qsTrId("ambience_sync-la-about_intro"),
                            //: About page, paragraph 2. Technical: root is the Unix superuser
                            //% "A background service running as root waits for changes to the ambience or to the settings on this page and applies them to Android (AppSupport). A second small service starts together with AppSupport and applies your settings again, so nothing is missed while Android was off."
                            qsTrId("ambience_sync-la-about_service"),
                            //: About page, paragraph 3
                            //% "Turning an option off, or uninstalling, restores Android to how it was before. For the cleanest result, uninstall while AppSupport is running."
                            qsTrId("ambience_sync-la-about_restore"),
                            //: About page, paragraph 4. Invites readers to fix or add translations; "AI" means artificial intelligence
                            //% "Many translations were first drafted with AI. If you spot a mistake or want to add your language, you can help on the project page."
                            qsTrId("ambience_sync-la-about_translate")
                        ]

                        delegate: Label {
                            x: Theme.horizontalPageMargin
                            width: parent.width - 2 * Theme.horizontalPageMargin
                            wrapMode: Text.Wrap
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.highlightColor
                            text: modelData
                        }
                    }


                    Button {
                        anchors.horizontalCenter: parent.horizontalCenter
                        //: Button that opens the project web page
                        //% "Open project page"
                        text: qsTrId("ambience_sync-bu-project_page")
                        onClicked: Qt.openUrlExternally("https://github.com/babooo/ambience-sync")
                    }
                }

                VerticalScrollDecorator {}
            }
        }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        PullDownMenu {
            MenuItem {
                //: Pull-down menu item that uninstalls the add-on
                //% "Uninstall"
                text: qsTrId("ambience_sync-me-uninstall")
                onClicked: Remorse.popupAction(
                    page,
                    //: Remorse timer text shown with a countdown, like Uninstalling ...
                    //% "Uninstalling Ambience Sync"
                    qsTrId("ambience_sync-re-uninstalling"),
                    function() {
                        uninstallConf.value = true
                        pageStack.pop()
                    })
            }

            MenuItem {
                //: Pull-down menu item that opens the About page
                //% "About"
                text: qsTrId("ambience_sync-me-about")
                onClicked: pageStack.push(aboutComponent)
            }
        }

        Column {
            id: column
            width: parent.width

            PageHeader {
                //: Page title and name of the entry in Settings
                //% "Android theme"
                title: qsTrId("ambience_sync-he-title")
            }

            SectionHeader {
                //: Section header for the color options
                //% "Color scheme"
                text: qsTrId("ambience_sync-se-color_scheme")
            }

            Label {
                visible: !page.colorsSupported
                x: Theme.horizontalPageMargin
                width: parent.width - 1 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.highlightColor
                //: Warning shown when this device's Android (AppSupport) cannot apply colors
                //% "Applying colors won't work with the Android (AppSupport) version available on this device"
                text: qsTrId("ambience_sync-la-colors_unsupported")
            }

            TextSwitch {
                //: Switch label
                //% "Sync ambience color"
                text: qsTrId("ambience_sync-ts-sync_color")
                //: Switch description. Primary color is Android's main accent color
                //% "Use the highlight color of the current ambience as the Android system's primary color. Turn this and Monochrome off to restore the default Android colors."
                description: qsTrId("ambience_sync-de-sync_color")
                automaticCheck: false
                // faded out and locked while Monochrome is on, or when colors can't
                // work here (it can still be switched off)
                enabled: !monochromeConf.value && (page.colorsSupported || enabledConf.value)
                checked: enabledConf.value
                onClicked: enabledConf.value = !enabledConf.value
            }

            ComboBox {
                width: parent.width
                //: Combo box label for the color style choice
                //% "Theme style"
                label: qsTrId("ambience_sync-co-theme_style")
                description: page.styleDescriptions[Math.max(currentIndex, 0)]
                enabled: enabledConf.value && page.colorsSupported
                // an old stored index (fallback)
                currentIndex: styleConf.value < 3 ? styleConf.value : 0
                
                menu: ContextMenu {
                    //: Menu item. Name of an Android (Material You) color style
                    //% "Tonal Spot"
                    MenuItem { text: qsTrId("ambience_sync-me-style_tonal") }
                    //: Menu item. Name of an Android (Material You) color style
                    //% "Vibrant"
                    MenuItem { text: qsTrId("ambience_sync-me-style_vibrant") }
                    //: Menu item. Name of an Android (Material You) color style
                    //% "Rainbow"
                    MenuItem { text: qsTrId("ambience_sync-me-style_rainbow") }
                }

                onCurrentIndexChanged: styleConf.value = currentIndex
            }

            TextSwitch {
                //: Switch label. Grayscale palette
                //% "Monochrome"
                text: qsTrId("ambience_sync-ts-monochrome")
                //: Switch description. Must match the wording of Sync ambience color
                //% "Give Android a grayscale palette without any color. This can't be combined with Sync ambience color."
                description: qsTrId("ambience_sync-de-monochrome")
                automaticCheck: false
                // faded out and locked while Sync ambience color is on, or when
                // colors can't work here (it can still be switched off)
                enabled: !enabledConf.value && (page.colorsSupported || monochromeConf.value)
                checked: monochromeConf.value
                onClicked: monochromeConf.value = !monochromeConf.value
            }

            SectionHeader {
                //: Section header for the dark and light theme option
                //% "Dark/light"
                text: qsTrId("ambience_sync-se-dark_light")
            }

            TextSwitch {
                //: Switch label. Style means the Dark or Light style of the ambience
                //% "Follow ambience style (Dark/Light)"
                text: qsTrId("ambience_sync-ts-follow_style")
                //: Switch description
                //% "Switch Android between its dark and light theme to match the Style of the current ambience"
                description: qsTrId("ambience_sync-de-follow_style")
                automaticCheck: false
                checked: followConf.value
                onClicked: followConf.value = !followConf.value
            }

              Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                //: Small caption above the pure black option. AMOLED is a screen type
                //% "AMOLED"
                text: qsTrId("ambience_sync-la-amoled")
                color: Theme.secondaryHighlightColor
                font.pixelSize: Theme.fontSizeExtraSmall
                horizontalAlignment: Text.AlignHCenter
                topPadding: Theme.paddingMedium
                }

            Label {
                visible: !page.colorsSupported
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                horizontalAlignment: Text.AlignHCenter
                color: Theme.secondaryHighlightColor
                //: Warning shown when this device's Android (AppSupport) cannot apply pure black
                //% "Pure black won't work with the Android (AppSupport) version available on this device"
                text: qsTrId("ambience_sync-la-black_unsupported")
            }

            TextSwitch {
                //: Switch label. True black instead of dark gray
                //% "Pure black"
                text: qsTrId("ambience_sync-ts-pure_black")
                //: Switch description. Theme style must match the Theme style label
                //% "Use pure black instead of gray for backgrounds in Android's dark theme. Background tint of selected Theme style won't apply, however its color will."
                description: qsTrId("ambience_sync-de-pure_black")
                automaticCheck: false
                // faded out and locked when colors can't work here, since pure black
                // needs the same overlay service (it can still be switched off)
                enabled: page.colorsSupported || pureBlackConf.value
                checked: pureBlackConf.value
                onClicked: pureBlackConf.value = !pureBlackConf.value
            }

            // only offered while Pure black is on; slides and fades in and out
            Item {
                width: parent.width
                height: pureBlackConf.value ? blackAllSwitch.height : 0
                opacity: pureBlackConf.value ? 1 : 0
                visible: height > 0
                clip: true

                Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.InOutQuad } }
                Behavior on opacity { FadeAnimation {} }

                TextSwitch {
                    id: blackAllSwitch
                    width: parent.width
                    //: Switch label, only shown while Pure black is on
                    //% "Black cards and surfaces"
                    text: qsTrId("ambience_sync-ts-black_surfaces")
                    //: Switch description
                    //% "Also make cards, sections and other raised surfaces pure black, so everything blends into the background. They can be hard to tell apart then."
                    description: qsTrId("ambience_sync-de-black_surfaces")
                    automaticCheck: false
                    enabled: page.colorsSupported || pureBlackAllConf.value
                    checked: pureBlackAllConf.value
                    onClicked: pureBlackAllConf.value = !pureBlackAllConf.value
                }
            }

            SectionHeader {
                //: Section header for the text size option
                //% "Text size"
                text: qsTrId("ambience_sync-se-text_size")
            }

            TextSwitch {
                //: Switch label
                //% "Match text size"
                text: qsTrId("ambience_sync-ts-match_text")
                //: Switch description. Display settings is the Sailfish settings page
                //% "Set Android's font size to match the text size chosen in Sailfish Display settings"
                description: qsTrId("ambience_sync-de-match_text")
                automaticCheck: false
                checked: textConf.value
                onClicked: textConf.value = !textConf.value
            }
        }

        VerticalScrollDecorator {}
    }
}
