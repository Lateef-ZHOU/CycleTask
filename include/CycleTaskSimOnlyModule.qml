pragma ComponentBehavior: Bound
import QtQuick
import Lidar.TaskUI
import QtQuick.Controls

// 两套层级在末端连接：本页面独持具体任务，计划与协程分别保持本编排的实现。
SimOnlyTaskModule {
    id: root
    objectName: "CycleTaskSimOnlyModule"
    readonly property string name: internals.task.displayName
    readonly property string subtitle: internals.task.subtitle
    settingsParameters: internals.task.settingsParameters
    // 创建参数直接写入唯一计划；页面编辑、预览和 start() 读取同一份值。
    property alias azimuths: plan.azimuths
    property alias elevation: plan.elevation
    required azimuths
    required elevation
    planPage: CycleTaskPlan { id: plan; task: internals.task }
    mainPages: [Page {
        title: qsTr("任务预览")
        contentItem: TaskPlanView {
            runState: root.runState
            settings: root
            plan: root.planPage
            pathStyle: BeamCompass.Cycle
        }
    }]

    function start(): bool {
        return internals.task.start(gimbal, [card], root.azimuths, root.elevation, accum, settle, true,
                                    "file:.", root.panSpeed, root.tiltSpeed)
    }
    function stop(): void { internals.task.stop() }
    Component.onCompleted: root.registerDevices(internals.task)
    QtObject {
        id: internals
        readonly property CycleTask task: root.CycleTask
    }
    Connections {
        target: internals.task
        function onRunChanged(state): void { root.runState = state }
        function onLogMessage(text): void { root.logMessage(text) }
        function onDeviceRemoved(device): void { root.forgetDevice(device) }
    }
}
