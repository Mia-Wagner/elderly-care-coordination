;; senior-care-hub
;; Comprehensive elderly care platform connecting seniors with family members, 
;; caregivers, and healthcare providers through IoT monitoring and emergency response

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROFILE-EXISTS (err u101))
(define-constant ERR-PROFILE-NOT-FOUND (err u102))
(define-constant ERR-CAREGIVER-NOT-FOUND (err u103))
(define-constant ERR-INVALID-VITAL (err u104))
(define-constant ERR-MEDICATION-NOT-FOUND (err u105))
(define-constant ERR-ALERT-NOT-FOUND (err u106))
(define-constant ERR-ALREADY-ASSIGNED (err u107))
(define-constant ERR-NOT-ASSIGNED (err u108))
(define-constant ERR-INVALID-SCHEDULE (err u109))
(define-constant ERR-MEDICATION-EXISTS (err u110))
(define-constant ERR-INVALID-TIME (err u111))
(define-constant ERR-DEVICE-NOT-FOUND (err u112))
(define-constant ERR-DEVICE-EXISTS (err u113))
(define-constant ERR-EMERGENCY-CONTACT-NOT-FOUND (err u114))
(define-constant ERR-NOT-FOUND (err u115))

;; Alert severity levels
(define-constant ALERT-INFO u1)
(define-constant ALERT-LOW u2)
(define-constant ALERT-MEDIUM u3)
(define-constant ALERT-HIGH u4)
(define-constant ALERT-CRITICAL u5)

;; Data Variables
(define-data-var profile-count uint u0)
(define-data-var medication-count uint u0)
(define-data-var alert-count uint u0)
(define-data-var device-count uint u0)

;; Data Maps

;; Senior profiles with comprehensive health information
(define-map senior-profiles
    principal
    {
        name: (string-ascii 100),
        date-of-birth: uint,
        address: (string-ascii 200),
        medical-conditions: (string-ascii 500),
        allergies: (string-ascii 300),
        blood-type: (string-ascii 10),
        insurance-id: (string-ascii 50),
        primary-doctor: (string-ascii 100),
        doctor-phone: (string-ascii 20),
        registered-at: uint,
        last-checkup: uint,
        active: bool
    }
)

;; Caregiver profiles with qualifications
(define-map caregiver-profiles
    principal
    {
        name: (string-ascii 100),
        license-number: (string-ascii 50),
        specialization: (string-ascii 200),
        years-experience: uint,
        phone: (string-ascii 20),
        email: (string-ascii 100),
        rating: uint,
        total-hours: uint,
        registered-at: uint,
        active: bool,
        verified: bool
    }
)

;; Caregiver assignments to seniors
(define-map caregiver-assignments
    {senior: principal, caregiver: principal}
    {
        assigned-at: uint,
        schedule-type: (string-ascii 50),
        hours-per-week: uint,
        hourly-rate: uint,
        start-date: uint,
        end-date: uint,
        active: bool,
        notes: (string-ascii 500)
    }
)

;; Health vital readings from IoT devices
(define-map vital-readings
    {senior: principal, timestamp: uint}
    {
        heart-rate: uint,
        blood-pressure-systolic: uint,
        blood-pressure-diastolic: uint,
        oxygen-saturation: uint,
        temperature: uint,
        glucose-level: uint,
        weight: uint,
        device-id: (string-ascii 50),
        recorded-by: principal
    }
)

;; Medication tracking
(define-map medications
    {senior: principal, medication-id: uint}
    {
        name: (string-ascii 100),
        dosage: (string-ascii 50),
        frequency: (string-ascii 100),
        prescribed-by: (string-ascii 100),
        prescribed-date: uint,
        start-date: uint,
        end-date: uint,
        instructions: (string-ascii 300),
        refill-due: uint,
        active: bool
    }
)

;; Medication adherence tracking
(define-map medication-logs
    {senior: principal, medication-id: uint, timestamp: uint}
    {
        taken: bool,
        taken-at: uint,
        confirmed-by: principal,
        notes: (string-ascii 200)
    }
)

;; Emergency alerts and incidents
(define-map emergency-alerts
    uint
    {
        senior: principal,
        alert-type: (string-ascii 50),
        severity: uint,
        description: (string-ascii 500),
        created-at: uint,
        resolved-at: (optional uint),
        resolved-by: (optional principal),
        location: (string-ascii 200),
        response-time: (optional uint),
        active: bool
    }
)

;; IoT device registration
(define-map iot-devices
    (string-ascii 50)
    {
        senior: principal,
        device-type: (string-ascii 50),
        model: (string-ascii 100),
        serial-number: (string-ascii 100),
        installed-at: uint,
        last-reading: uint,
        battery-level: uint,
        active: bool
    }
)

;; Family/emergency contacts
(define-map emergency-contacts
    {senior: principal, contact-id: uint}
    {
        name: (string-ascii 100),
        relationship: (string-ascii 50),
        phone: (string-ascii 20),
        email: (string-ascii 100),
        address: (string-ascii 200),
        priority: uint,
        can-authorize: bool
    }
)

;; Visit schedule tracking
(define-map scheduled-visits
    {senior: principal, caregiver: principal, scheduled-time: uint}
    {
        duration-minutes: uint,
        visit-type: (string-ascii 100),
        notes: (string-ascii 300),
        completed: bool,
        completed-at: (optional uint),
        canceled: bool,
        cancel-reason: (optional (string-ascii 200))
    }
)

;; Public Functions

;; Register senior profile
(define-public (register-senior-profile 
    (name (string-ascii 100))
    (date-of-birth uint)
    (address (string-ascii 200))
    (medical-conditions (string-ascii 500))
    (allergies (string-ascii 300))
    (blood-type (string-ascii 10))
    (insurance-id (string-ascii 50))
    (primary-doctor (string-ascii 100))
    (doctor-phone (string-ascii 20)))
    (let
        ((senior tx-sender)
         (current-time stacks-block-height))
        (asserts! (is-none (map-get? senior-profiles senior)) ERR-PROFILE-EXISTS)
        (map-set senior-profiles senior {
            name: name,
            date-of-birth: date-of-birth,
            address: address,
            medical-conditions: medical-conditions,
            allergies: allergies,
            blood-type: blood-type,
            insurance-id: insurance-id,
            primary-doctor: primary-doctor,
            doctor-phone: doctor-phone,
            registered-at: current-time,
            last-checkup: current-time,
            active: true
        })
        (var-set profile-count (+ (var-get profile-count) u1))
        (ok true)
    )
)

;; Register caregiver profile
(define-public (register-caregiver 
    (name (string-ascii 100))
    (license-number (string-ascii 50))
    (specialization (string-ascii 200))
    (years-experience uint)
    (phone (string-ascii 20))
    (email (string-ascii 100)))
    (let
        ((caregiver tx-sender)
         (current-time stacks-block-height))
        (asserts! (is-none (map-get? caregiver-profiles caregiver)) ERR-PROFILE-EXISTS)
        (map-set caregiver-profiles caregiver {
            name: name,
            license-number: license-number,
            specialization: specialization,
            years-experience: years-experience,
            phone: phone,
            email: email,
            rating: u0,
            total-hours: u0,
            registered-at: current-time,
            active: true,
            verified: false
        })
        (ok true)
    )
)

;; Assign caregiver to senior
(define-public (assign-caregiver 
    (senior principal)
    (caregiver principal)
    (schedule-type (string-ascii 50))
    (hours-per-week uint)
    (hourly-rate uint)
    (start-date uint)
    (end-date uint)
    (notes (string-ascii 500)))
    (let
        ((current-time stacks-block-height)
         (senior-profile (unwrap! (map-get? senior-profiles senior) ERR-PROFILE-NOT-FOUND))
         (caregiver-profile (unwrap! (map-get? caregiver-profiles caregiver) ERR-CAREGIVER-NOT-FOUND)))
        (asserts! (or (is-eq tx-sender senior) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
        (asserts! (is-none (map-get? caregiver-assignments {senior: senior, caregiver: caregiver})) ERR-ALREADY-ASSIGNED)
        (asserts! (< start-date end-date) ERR-INVALID-SCHEDULE)
        (map-set caregiver-assignments {senior: senior, caregiver: caregiver} {
            assigned-at: current-time,
            schedule-type: schedule-type,
            hours-per-week: hours-per-week,
            hourly-rate: hourly-rate,
            start-date: start-date,
            end-date: end-date,
            active: true,
            notes: notes
        })
        (ok true)
    )
)

;; Record vital signs from IoT device
(define-public (record-vitals 
    (senior principal)
    (heart-rate uint)
    (bp-systolic uint)
    (bp-diastolic uint)
    (oxygen-sat uint)
    (temperature uint)
    (glucose uint)
    (weight uint)
    (device-id (string-ascii 50)))
    (let
        ((current-time stacks-block-height)
         (senior-profile (unwrap! (map-get? senior-profiles senior) ERR-PROFILE-NOT-FOUND)))
        (map-set vital-readings {senior: senior, timestamp: current-time} {
            heart-rate: heart-rate,
            blood-pressure-systolic: bp-systolic,
            blood-pressure-diastolic: bp-diastolic,
            oxygen-saturation: oxygen-sat,
            temperature: temperature,
            glucose-level: glucose,
            weight: weight,
            device-id: device-id,
            recorded-by: tx-sender
        })
        (ok true)
    )
)

;; Add medication for senior
(define-public (add-medication 
    (senior principal)
    (name (string-ascii 100))
    (dosage (string-ascii 50))
    (frequency (string-ascii 100))
    (prescribed-by (string-ascii 100))
    (prescribed-date uint)
    (start-date uint)
    (end-date uint)
    (instructions (string-ascii 300))
    (refill-due uint))
    (let
        ((current-med-id (var-get medication-count))
         (new-med-id (+ current-med-id u1))
         (senior-profile (unwrap! (map-get? senior-profiles senior) ERR-PROFILE-NOT-FOUND)))
        (asserts! (or (is-eq tx-sender senior) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
        (map-set medications {senior: senior, medication-id: new-med-id} {
            name: name,
            dosage: dosage,
            frequency: frequency,
            prescribed-by: prescribed-by,
            prescribed-date: prescribed-date,
            start-date: start-date,
            end-date: end-date,
            instructions: instructions,
            refill-due: refill-due,
            active: true
        })
        (var-set medication-count new-med-id)
        (ok new-med-id)
    )
)

;; Log medication taken
(define-public (log-medication 
    (senior principal)
    (medication-id uint)
    (taken bool)
    (notes (string-ascii 200)))
    (let
        ((current-time stacks-block-height)
         (medication (unwrap! (map-get? medications {senior: senior, medication-id: medication-id}) ERR-MEDICATION-NOT-FOUND)))
        (map-set medication-logs {senior: senior, medication-id: medication-id, timestamp: current-time} {
            taken: taken,
            taken-at: current-time,
            confirmed-by: tx-sender,
            notes: notes
        })
        (ok true)
    )
)

;; Create emergency alert
(define-public (create-emergency-alert 
    (senior principal)
    (alert-type (string-ascii 50))
    (severity uint)
    (description (string-ascii 500))
    (location (string-ascii 200)))
    (let
        ((current-alert-id (var-get alert-count))
         (new-alert-id (+ current-alert-id u1))
         (current-time stacks-block-height)
         (senior-profile (unwrap! (map-get? senior-profiles senior) ERR-PROFILE-NOT-FOUND)))
        (asserts! (<= severity ALERT-CRITICAL) ERR-INVALID-VITAL)
        (map-set emergency-alerts new-alert-id {
            senior: senior,
            alert-type: alert-type,
            severity: severity,
            description: description,
            created-at: current-time,
            resolved-at: none,
            resolved-by: none,
            location: location,
            response-time: none,
            active: true
        })
        (var-set alert-count new-alert-id)
        (ok new-alert-id)
    )
)

;; Resolve emergency alert
(define-public (resolve-alert (alert-id uint))
    (let
        ((alert (unwrap! (map-get? emergency-alerts alert-id) ERR-ALERT-NOT-FOUND))
         (current-time stacks-block-height))
        (asserts! (get active alert) ERR-ALERT-NOT-FOUND)
        (map-set emergency-alerts alert-id (merge alert {
            resolved-at: (some current-time),
            resolved-by: (some tx-sender),
            response-time: (some (- current-time (get created-at alert))),
            active: false
        }))
        (ok true)
    )
)

;; Register IoT device
(define-public (register-iot-device 
    (senior principal)
    (device-id (string-ascii 50))
    (device-type (string-ascii 50))
    (model (string-ascii 100))
    (serial-number (string-ascii 100)))
    (let
        ((current-time stacks-block-height)
         (senior-profile (unwrap! (map-get? senior-profiles senior) ERR-PROFILE-NOT-FOUND)))
        (asserts! (or (is-eq tx-sender senior) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
        (asserts! (is-none (map-get? iot-devices device-id)) ERR-DEVICE-EXISTS)
        (map-set iot-devices device-id {
            senior: senior,
            device-type: device-type,
            model: model,
            serial-number: serial-number,
            installed-at: current-time,
            last-reading: current-time,
            battery-level: u100,
            active: true
        })
        (var-set device-count (+ (var-get device-count) u1))
        (ok true)
    )
)

;; Add emergency contact
(define-public (add-emergency-contact 
    (senior principal)
    (contact-id uint)
    (name (string-ascii 100))
    (relationship (string-ascii 50))
    (phone (string-ascii 20))
    (email (string-ascii 100))
    (address (string-ascii 200))
    (priority uint)
    (can-authorize bool))
    (let
        ((senior-profile (unwrap! (map-get? senior-profiles senior) ERR-PROFILE-NOT-FOUND)))
        (asserts! (or (is-eq tx-sender senior) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
        (map-set emergency-contacts {senior: senior, contact-id: contact-id} {
            name: name,
            relationship: relationship,
            phone: phone,
            email: email,
            address: address,
            priority: priority,
            can-authorize: can-authorize
        })
        (ok true)
    )
)

;; Schedule visit
(define-public (schedule-visit 
    (senior principal)
    (caregiver principal)
    (scheduled-time uint)
    (duration-minutes uint)
    (visit-type (string-ascii 100))
    (notes (string-ascii 300)))
    (let
        ((assignment (unwrap! (map-get? caregiver-assignments {senior: senior, caregiver: caregiver}) ERR-NOT-ASSIGNED)))
        (asserts! (get active assignment) ERR-NOT-ASSIGNED)
        (map-set scheduled-visits {senior: senior, caregiver: caregiver, scheduled-time: scheduled-time} {
            duration-minutes: duration-minutes,
            visit-type: visit-type,
            notes: notes,
            completed: false,
            completed-at: none,
            canceled: false,
            cancel-reason: none
        })
        (ok true)
    )
)

;; Complete visit
(define-public (complete-visit 
    (senior principal)
    (caregiver principal)
    (scheduled-time uint))
    (let
        ((visit (unwrap! (map-get? scheduled-visits {senior: senior, caregiver: caregiver, scheduled-time: scheduled-time}) ERR-NOT-FOUND))
         (current-time stacks-block-height))
        (asserts! (is-eq tx-sender caregiver) ERR-NOT-AUTHORIZED)
        (asserts! (not (get completed visit)) ERR-NOT-FOUND)
        (map-set scheduled-visits {senior: senior, caregiver: caregiver, scheduled-time: scheduled-time} 
            (merge visit {
                completed: true,
                completed-at: (some current-time)
            }))
        (ok true)
    )
)

;; Read-only functions

(define-read-only (get-senior-profile (senior principal))
    (map-get? senior-profiles senior)
)

(define-read-only (get-caregiver-profile (caregiver principal))
    (map-get? caregiver-profiles caregiver)
)

(define-read-only (get-assignment (senior principal) (caregiver principal))
    (map-get? caregiver-assignments {senior: senior, caregiver: caregiver})
)

(define-read-only (get-vital-reading (senior principal) (timestamp uint))
    (map-get? vital-readings {senior: senior, timestamp: timestamp})
)

(define-read-only (get-medication (senior principal) (medication-id uint))
    (map-get? medications {senior: senior, medication-id: medication-id})
)

(define-read-only (get-medication-log (senior principal) (medication-id uint) (timestamp uint))
    (map-get? medication-logs {senior: senior, medication-id: medication-id, timestamp: timestamp})
)

(define-read-only (get-emergency-alert (alert-id uint))
    (map-get? emergency-alerts alert-id)
)

(define-read-only (get-iot-device (device-id (string-ascii 50)))
    (map-get? iot-devices device-id)
)

(define-read-only (get-emergency-contact (senior principal) (contact-id uint))
    (map-get? emergency-contacts {senior: senior, contact-id: contact-id})
)

(define-read-only (get-scheduled-visit (senior principal) (caregiver principal) (scheduled-time uint))
    (map-get? scheduled-visits {senior: senior, caregiver: caregiver, scheduled-time: scheduled-time})
)

(define-read-only (get-profile-count)
    (var-get profile-count)
)

(define-read-only (get-medication-count)
    (var-get medication-count)
)

(define-read-only (get-alert-count)
    (var-get alert-count)
)

(define-read-only (get-device-count)
    (var-get device-count)
)

(define-read-only (get-contract-owner)
    CONTRACT-OWNER
)

;; title: senior-care-hub
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

