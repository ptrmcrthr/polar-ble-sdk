//
//  PolarBleApi+FileTransferSession.swift
//  PolarBleSdk
//
//  Created on 2026-12-17.
//

import Foundation

public extension PolarBleApi {
    /// Start a PS-FTP file transfer session without starting a full device sync.
    /// Serialize with other file operations. Pair a successful open with
    /// endFileTransferSession on the same connection, including on cancellation.
    func beginFileTransferSession(identifier: String) async throws {
        guard let sdk = self as? PolarBleApiImpl else { throw PolarErrors.operationNotSupported }
        let session = try sdk.serviceClientUtils.sessionFtpClientReady(identifier)
        guard let client = session.fetchGattClient(BlePsFtpClient.PSFTP_SERVICE) as? BlePsFtpClient else {
            throw PolarErrors.serviceNotFound
        }
        _ = try await client.query(Protocol_PbPFtpQuery.requestSynchronization.rawValue, parameters: nil)
        try await client.sendNotification(Protocol_PbPFtpHostToDevNotification.initializeSession.rawValue,
                                          parameters: nil)
    }

    /// End only the file transfer session. No STOP_SYNC is due without START_SYNC.
    func endFileTransferSession(identifier: String) async throws {
        guard let sdk = self as? PolarBleApiImpl else { throw PolarErrors.operationNotSupported }
        try await sdk.sendTerminateSessionNotification(identifier: identifier)
    }
}
