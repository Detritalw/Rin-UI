import QtQuick 2.15
import QtQuick.Window 2.15
import Qt5Compat.GraphicalEffects
import "../components"
import "../themes"
import "../utils"
// import "../assets/fonts/FluentSystemIcons-Index.js" as Icons


Item {
    id: root
    property string icon: ""  // 字体图标（如 "\uf103"）
    property alias name: root.icon  // 兼容
    property alias bold: text.font.bold  // 补充
    property alias weight: text.font.weight  // 补充alias
    property string source: ""  // 图片路径（如 "icons/image.png"）
    property alias color: text.color
    // property string fontSource: Qt.resolvedUrl("../assets/fonts/" + Theme.currentTheme.typography.fontIcon)
    // property string fontSource: Qt.resolvedUrl("../assets/fonts/FluentSystemIcons-Resizable.ttf")  // 字体图标路径

    property int size: 16  // 默认尺寸
    property bool enableColorOverlay: false  // 颜色覆盖层(用于 SVG 图标主题色适配)

    // 圆形 / 圆角裁剪（侧边栏通行证头像等）
    property bool circular: false
    property real radius: 0
    // true：裁剪填充；false：等比适应
    property bool cropToFit: true

    readonly property real effectiveRadius: circular ? (size / 2.0) : radius

    // 计算是否是字体图标
    property bool isUnicode: icon.length === 1  // 判断是否为单字符（字体图标通常是单个字符）
    property bool isFontIcon: source === ""  // 判断是否为字体图标
    property bool isSvg: source.toString().toLowerCase().endsWith(".svg")  // 判断是否为 SVG 图标
    readonly property bool useRoundMask: effectiveRadius > 0 && source !== ""

    // 匹配尺寸
    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    Text {
        id: text
        anchors.centerIn: parent
        visible: isFontIcon

        // 主题切换动画
        Behavior on color {
            ColorAnimation {
                duration: 250
                easing.type: Easing.OutQuart
            }
        }
        // text: isFontIcon ? icon : ""  // 仅当 `icon` 是单字符时显示
        text: isUnicode ? icon : String.fromCharCode(Utils.fontIconIndex[icon])  // 显示 FluentSystemIcons 字体图标
        font.family: Utils.iconFontFamily
        font.pixelSize: size
        lineHeight: size
    }

    Image {
        id: iconImage
        anchors.centerIn: parent
        source: root.source  // 仅当 `icon` 不是字体图标时加载图片
        width: size
        height: size
        mipmap: true
        fillMode: (useRoundMask && cropToFit) ? Image.PreserveAspectCrop : Image.PreserveAspectFit
        // 圆角遮罩时由 layer 绘制；SVG 着色时由 ColorOverlay 绘制
        visible: useRoundMask || !isSvg || !enableColorOverlay
        smooth: true

        // 圆形头像：OpacityMask + HiDPI textureSize（与 Avatar.qml 一致）
        layer.enabled: useRoundMask
        layer.smooth: false
        layer.mipmap: false
        layer.textureSize: useRoundMask ? Qt.size(
            Math.max(1, Math.ceil(width * Screen.devicePixelRatio)),
            Math.max(1, Math.ceil(height * Screen.devicePixelRatio))
        ) : undefined
        layer.effect: OpacityMask {
            maskSource: Rectangle {
                width: iconImage.width
                height: iconImage.height
                radius: root.effectiveRadius
            }
        }
    }

    // SVG 图标颜色覆盖层,使 SVG 图标适配主题颜色
    ColorOverlay {
        anchors.fill: iconImage
        source: iconImage
        color: root.color
        visible: !useRoundMask && isSvg && enableColorOverlay  // 启用颜色覆盖时生效
    }
}
